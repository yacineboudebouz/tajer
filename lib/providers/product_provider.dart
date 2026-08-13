import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../data/models/product.dart';
import '../data/models/enums.dart';
import '../data/datasources/database_helper.dart';

class ProductProvider extends ChangeNotifier {
  List<Product> _products = [];
  bool _isLoading = false;
  String? _error;
  String _searchQuery = '';
  String? _categoryFilter;
  ProductSortType _sortType = ProductSortType.recentlyAdded;
  bool _showFavoritesOnly = false;

  List<Product> get products => _filteredProducts;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get searchQuery => _searchQuery;
  String? get categoryFilter => _categoryFilter;
  ProductSortType get sortType => _sortType;
  bool get showFavoritesOnly => _showFavoritesOnly;

  List<Product> get _filteredProducts {
    var filtered = List<Product>.from(_products);

    if (_searchQuery.isNotEmpty) {
      filtered = filtered
          .where((p) =>
              p.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              (p.barcode?.toLowerCase().contains(_searchQuery.toLowerCase()) ??
                  false))
          .toList();
    }

    if (_categoryFilter != null) {
      filtered = filtered.where((p) => p.categoryId == _categoryFilter).toList();
    }

    if (_showFavoritesOnly) {
      filtered = filtered.where((p) => p.isFavorite).toList();
    }

    switch (_sortType) {
      case ProductSortType.name:
        filtered.sort((a, b) => a.name.compareTo(b.name));
        break;
      case ProductSortType.priceAsc:
        filtered.sort((a, b) => a.price.compareTo(b.price));
        break;
      case ProductSortType.priceDesc:
        filtered.sort((a, b) => b.price.compareTo(a.price));
        break;
      case ProductSortType.recentlyAdded:
        filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
    }

    return filtered;
  }

  ProductProvider() {
    loadProducts();
  }

  Future<void> loadProducts() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final db = await DatabaseHelper().database;
      final result = await db.query('products', orderBy: 'createdAt DESC');
      _products = result.map((e) => Product.fromJson(e)).toList();
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setCategoryFilter(String? categoryId) {
    _categoryFilter = categoryId;
    notifyListeners();
  }

  void setSortType(ProductSortType type) {
    _sortType = type;
    notifyListeners();
  }

  void toggleFavoritesOnly() {
    _showFavoritesOnly = !_showFavoritesOnly;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _categoryFilter = null;
    _sortType = ProductSortType.recentlyAdded;
    _showFavoritesOnly = false;
    notifyListeners();
  }

  Product? getProductById(String id) {
    try {
      return _products.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  Product? getProductByBarcode(String barcode) {
    try {
      return _products.firstWhere((p) => p.barcode == barcode);
    } catch (_) {
      return null;
    }
  }

  Future<void> addProduct({
    required String name,
    required double price,
    String? barcode,
    String? description,
    required String categoryId,
    int? stockQuantity,
    String? imagePath,
  }) async {
    final product = Product(
      id: const Uuid().v4(),
      name: name,
      price: price,
      barcode: barcode,
      description: description,
      categoryId: categoryId,
      stockQuantity: stockQuantity,
      imagePath: imagePath,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    try {
      final db = await DatabaseHelper().database;
      await db.insert('products', product.toJson());
      _products.insert(0, product);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> updateProduct(Product product) async {
    final updated = product.copyWith(updatedAt: DateTime.now());

    try {
      final db = await DatabaseHelper().database;
      await db.update(
        'products',
        updated.toJson(),
        where: 'id = ?',
        whereArgs: [product.id],
      );
      final index = _products.indexWhere((p) => p.id == product.id);
      if (index != -1) {
        _products[index] = updated;
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> deleteProduct(String id) async {
    try {
      final db = await DatabaseHelper().database;
      await db.delete('products', where: 'id = ?', whereArgs: [id]);
      _products.removeWhere((p) => p.id == id);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> toggleFavorite(String id) async {
    final product = getProductById(id);
    if (product == null) return;

    final updated = product.copyWith(
      isFavorite: !product.isFavorite,
      updatedAt: DateTime.now(),
    );

    await updateProduct(updated);
  }

  Future<void> duplicateProduct(String id) async {
    final product = getProductById(id);
    if (product == null) return;

    await addProduct(
      name: '${product.name} (Copy)',
      price: product.price,
      barcode: null,
      description: product.description,
      categoryId: product.categoryId,
      stockQuantity: product.stockQuantity,
      imagePath: product.imagePath,
    );
  }

  Future<void> updatePrice(String id, double price) async {
    final product = getProductById(id);
    if (product == null) return;

    final updated = product.copyWith(
      price: price,
      updatedAt: DateTime.now(),
    );

    await updateProduct(updated);
  }

  List<Product> getFavoriteProducts() {
    return _products.where((p) => p.isFavorite).toList();
  }

  Future<void> updateStock(String id, int quantity) async {
    final product = getProductById(id);
    if (product == null) return;

    final updated = product.copyWith(
      stockQuantity: quantity,
      updatedAt: DateTime.now(),
    );

    await updateProduct(updated);
  }
}