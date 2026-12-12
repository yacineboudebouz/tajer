import '../datasources/database_helper.dart';
import '../models/enums.dart';
import '../models/page_result.dart';
import '../models/product.dart';

class ProductRepository {
  final DatabaseHelper _databaseHelper;

  ProductRepository({DatabaseHelper? databaseHelper})
    : _databaseHelper = databaseHelper ?? DatabaseHelper();

  Future<PageResult<Product>> fetchProducts({
    required int limit,
    required int offset,
    String searchQuery = '',
    String? categoryId,
    bool favoritesOnly = false,
    ProductSortType sortType = ProductSortType.recentlyAdded,
  }) async {
    final db = await _databaseHelper.database;
    final (where, arguments) = _whereClause(
      searchQuery: searchQuery,
      categoryId: categoryId,
      favoritesOnly: favoritesOnly,
    );

    final rows = await db.query(
      'products',
      where: where,
      whereArgs: arguments,
      orderBy: _orderBy(sortType),
      limit: limit + 1,
      offset: offset,
    );
    final hasMore = rows.length > limit;
    final pageRows = hasMore ? rows.take(limit) : rows;
    return PageResult(
      items: pageRows.map(Product.fromJson).toList(),
      hasMore: hasMore,
    );
  }

  /// Total number of products matching the same filters as [fetchProducts],
  /// for labels like "All (6)".
  Future<int> countProducts({
    String searchQuery = '',
    String? categoryId,
    bool favoritesOnly = false,
  }) async {
    final db = await _databaseHelper.database;
    final (where, arguments) = _whereClause(
      searchQuery: searchQuery,
      categoryId: categoryId,
      favoritesOnly: favoritesOnly,
    );
    final rows = await db.rawQuery(
      where == null
          ? 'SELECT COUNT(*) AS c FROM products'
          : 'SELECT COUNT(*) AS c FROM products WHERE $where',
      arguments,
    );
    return (rows.first['c'] as num).toInt();
  }

  (String?, List<Object?>) _whereClause({
    required String searchQuery,
    String? categoryId,
    required bool favoritesOnly,
  }) {
    final clauses = <String>[];
    final arguments = <Object?>[];
    final normalizedQuery = searchQuery.trim().toLowerCase();

    if (normalizedQuery.isNotEmpty) {
      clauses.add(
        '(LOWER(name) LIKE ? OR LOWER(COALESCE(barcode, \'\')) LIKE ?)',
      );
      final pattern = '%$normalizedQuery%';
      arguments.addAll([pattern, pattern]);
    }
    if (categoryId != null) {
      clauses.add('categoryId = ?');
      arguments.add(categoryId);
    }
    if (favoritesOnly) clauses.add('isFavorite = 1');

    return (clauses.isEmpty ? null : clauses.join(' AND '), arguments);
  }

  Future<Product?> findByBarcode(String barcode) async {
    final code = barcode.trim();
    if (code.isEmpty) return null;

    final db = await _databaseHelper.database;
    final rows = await db.query(
      'products',
      // The exact match keeps the barcode index in play; TRIM() also catches
      // rows saved before barcodes were normalised on write.
      where: 'barcode = ? OR TRIM(barcode) = ?',
      whereArgs: [code, code],
      orderBy: 'updatedAt DESC',
      limit: 1,
    );
    return rows.isEmpty ? null : Product.fromJson(rows.first);
  }

  Future<Product?> findById(String id) async {
    final db = await _databaseHelper.database;
    final rows = await db.query(
      'products',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : Product.fromJson(rows.first);
  }

  Future<void> insert(Product product) async {
    final db = await _databaseHelper.database;
    await db.insert('products', product.toJson());
  }

  Future<void> update(Product product) async {
    final db = await _databaseHelper.database;
    await db.update(
      'products',
      product.toJson(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  Future<void> delete(String id) async {
    final db = await _databaseHelper.database;
    await db.delete('products', where: 'id = ?', whereArgs: [id]);
  }

  String _orderBy(ProductSortType sortType) {
    return switch (sortType) {
      ProductSortType.name => 'name COLLATE NOCASE ASC, id ASC',
      ProductSortType.priceAsc => 'price ASC, id ASC',
      ProductSortType.priceDesc => 'price DESC, id DESC',
      ProductSortType.recentlyAdded => 'createdAt DESC, id DESC',
    };
  }
}
