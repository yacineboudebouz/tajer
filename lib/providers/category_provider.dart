import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../data/models/category.dart';
import '../data/datasources/database_helper.dart';

class CategoryProvider extends ChangeNotifier {
  List<Category> _categories = [];
  Map<String, int> _productCounts = {};
  bool _isLoading = false;
  String? _error;

  List<Category> get categories => _categories;

  /// Number of products in each category, keyed by category id.
  Map<String, int> get productCounts => Map.unmodifiable(_productCounts);

  int productCountFor(String categoryId) => _productCounts[categoryId] ?? 0;
  bool get isLoading => _isLoading;
  String? get error => _error;

  CategoryProvider() {
    loadCategories();
  }

  Future<void> loadCategories() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final db = await DatabaseHelper().database;
      final result = await db.query('categories', orderBy: 'name ASC');
      _categories = result.map((e) => Category.fromJson(e)).toList();
      final countRows = await db.rawQuery(
        'SELECT categoryId, COUNT(*) AS c FROM products '
        'WHERE categoryId IS NOT NULL GROUP BY categoryId',
      );
      _productCounts = {
        for (final row in countRows)
          row['categoryId'] as String: (row['c'] as num).toInt(),
      };
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Category? getCategoryById(String id) {
    try {
      return _categories.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> addCategory(String name, {String? description}) async {
    final category = Category(
      id: const Uuid().v4(),
      name: name,
      description: description,
      createdAt: DateTime.now(),
    );

    try {
      final db = await DatabaseHelper().database;
      await db.insert('categories', category.toJson());
      _categories.add(category);
      _categories.sort((a, b) => a.name.compareTo(b.name));
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> updateCategory(Category category) async {
    try {
      final db = await DatabaseHelper().database;
      await db.update(
        'categories',
        category.toJson(),
        where: 'id = ?',
        whereArgs: [category.id],
      );
      final index = _categories.indexWhere((c) => c.id == category.id);
      if (index != -1) {
        _categories[index] = category;
        _categories.sort((a, b) => a.name.compareTo(b.name));
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> deleteCategory(String id) async {
    try {
      final db = await DatabaseHelper().database;
      await db.delete('categories', where: 'id = ?', whereArgs: [id]);
      _categories.removeWhere((c) => c.id == id);
      _productCounts.remove(id);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  List<Category> searchCategories(String query) {
    if (query.isEmpty) return _categories;
    return _categories
        .where((c) => c.name.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }
}
