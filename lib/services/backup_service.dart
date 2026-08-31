import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../data/datasources/database_helper.dart';
import '../data/models/product.dart';

/// Handles import / export / backup / restore against the SQLite database and
/// the device file system. All methods throw on failure; callers catch and
/// report to the user.
class BackupService {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  /// Exports all products to a JSON file in the app documents directory and
  /// returns its path. The file is a JSON array of product objects.
  Future<String> exportProducts() async {
    final db = await _dbHelper.database;
    final rows = await db.query('products', orderBy: 'createdAt DESC');
    final products = rows.map((e) => Product.fromJson(e)).toList();
    final json = jsonEncode(products.map((p) => p.toJson()).toList());

    final dir = await getApplicationDocumentsDirectory();
    final path = join(dir.path, 'products_${_stamp()}.json');
    await File(path).writeAsString(json);
    return path;
  }

  /// Creates a full backup (categories, products, carts, cart items, sales,
  /// sale items, settings) and returns its path.
  Future<String> createBackup() async {
    final db = await _dbHelper.database;
    final data = <String, dynamic>{
      'app': 'tajer',
      'version': 1,
      'createdAt': DateTime.now().toIso8601String(),
      'categories': await db.query('categories'),
      'products': await db.query('products'),
      'carts': await db.query('carts'),
      'cartItems': await db.query('cart_items'),
      'sales': await db.query('sales'),
      'saleItems': await db.query('sale_items'),
      'settings': (await db.query(
        'settings',
        where: 'id = ?',
        whereArgs: [1],
      )).firstOrNull,
    };

    final dir = await getApplicationDocumentsDirectory();
    final path = join(dir.path, 'backup_${_stamp()}.json');
    await File(path).writeAsString(jsonEncode(data));
    return path;
  }

  /// Imports products from a JSON file. When [replace] is true, all existing
  /// products are removed first; otherwise products with a matching id are
  /// updated and the rest inserted. Returns the number of products written.
  Future<int> importProducts(File file, {required bool replace}) async {
    final decoded = jsonDecode(await file.readAsString());
    if (decoded is! List) throw const FormatException('Not a product list');
    final db = await _dbHelper.database;

    return db.transaction((txn) async {
      if (replace) await txn.delete('products');
      var count = 0;
      for (final raw in decoded) {
        final product = _toProduct(Map<String, dynamic>.from(raw as Map));
        final existing = replace
            ? <Map<String, Object?>>[]
            : await txn.query(
                'products',
                where: 'id = ?',
                whereArgs: [product.id],
              );
        if (existing.isNotEmpty) {
          await txn.update(
            'products',
            product.toJson(),
            where: 'id = ?',
            whereArgs: [product.id],
          );
        } else {
          await txn.insert(
            'products',
            product.toJson(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
        count++;
      }
      return count;
    });
  }

  /// Restores a full backup, replacing ALL current data. Destructive.
  Future<void> restoreBackup(File file) async {
    final decoded = jsonDecode(await file.readAsString());
    if (decoded is! Map) throw const FormatException('Not a backup file');
    final data = Map<String, dynamic>.from(decoded);
    final db = await _dbHelper.database;

    await db.transaction((txn) async {
      // Wipe in dependency order.
      await txn.delete('sale_items');
      await txn.delete('sales');
      await txn.delete('cart_items');
      await txn.delete('carts');
      await txn.delete('products');
      await txn.delete('categories');

      await _insertAll(txn, 'categories', data['categories']);
      await _insertAll(txn, 'products', data['products']);
      await _insertAll(txn, 'carts', data['carts']);
      await _insertAll(txn, 'cart_items', data['cartItems']);
      await _insertAll(txn, 'sales', data['sales']);
      await _insertAll(txn, 'sale_items', data['saleItems']);

      final settings = data['settings'];
      if (settings is Map) {
        await txn.delete('settings');
        await txn.insert('settings', {
          'id': 1,
          ...Map<String, dynamic>.from(settings),
        });
      }
    });
  }

  /// Lists backup files in the documents directory, newest first.
  Future<List<File>> listBackups() async {
    final dir = await getApplicationDocumentsDirectory();
    final files = dir
        .listSync()
        .whereType<File>()
        .where(
          (f) =>
              basename(f.path).startsWith('backup_') &&
              f.path.endsWith('.json'),
        )
        .toList();
    files.sort(
      (a, b) => b.statSync().modified.compareTo(a.statSync().modified),
    );
    return files;
  }

  Future<void> deleteBackup(File file) async {
    if (await file.exists()) await file.delete();
  }

  // ---- helpers ----

  Future<void> _insertAll(Transaction txn, String table, dynamic rows) async {
    if (rows is! List) return;
    for (final row in rows) {
      if (row is Map) {
        await txn.insert(
          table,
          Map<String, dynamic>.from(row),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    }
  }

  /// Builds a [Product] from either a full export map or a minimal
  /// `{name, price, barcode?}` map (as in the spec example).
  Product _toProduct(Map<String, dynamic> m) {
    final hasFull =
        m['id'] is String &&
        m['createdAt'] is String &&
        m['updatedAt'] is String;
    if (hasFull) return Product.fromJson(m);

    return Product(
      id: m['id'] as String? ?? const Uuid().v4(),
      name: m['name'] as String,
      price: (m['price'] as num).toDouble(),
      barcode: m['barcode'] as String?,
      description: m['description'] as String?,
      categoryId: m['categoryId'] as String? ?? '',
      stockQuantity: m['stockQuantity'] as int?,
      imagePath: m['imagePath'] as String?,
      isFavorite: m['isFavorite'] == 1,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  String _stamp() {
    final n = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    return '${n.year}_${two(n.month)}_${two(n.day)}_${two(n.hour)}_${two(n.minute)}';
  }
}
