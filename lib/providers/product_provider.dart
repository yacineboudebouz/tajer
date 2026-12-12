import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../data/models/enums.dart';
import '../data/models/product.dart';
import '../data/repositories/product_repository.dart';

class ProductProvider extends ChangeNotifier {
  static const int pageSize = 50;

  final ProductRepository _repository;
  List<Product> _products = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  String? _error;
  String _searchQuery = '';
  String? _categoryFilter;
  ProductSortType _sortType = ProductSortType.recentlyAdded;
  bool _showFavoritesOnly = false;
  int _requestId = 0;
  int _totalCount = 0;

  ProductProvider({ProductRepository? repository})
    : _repository = repository ?? ProductRepository() {
    loadProducts();
  }

  List<Product> get products => List.unmodifiable(_products);
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _hasMore;
  String? get error => _error;
  String get searchQuery => _searchQuery;
  String? get categoryFilter => _categoryFilter;
  ProductSortType get sortType => _sortType;
  bool get showFavoritesOnly => _showFavoritesOnly;

  /// Products matching the current filters/search (for "All (6)" labels).
  int get totalCount => _totalCount;

  Future<void> loadProducts() async {
    final requestId = ++_requestId;
    _isLoading = true;
    _isLoadingMore = false;
    _error = null;
    notifyListeners();

    try {
      final page = await _repository.fetchProducts(
        limit: pageSize,
        offset: 0,
        searchQuery: _searchQuery,
        categoryId: _categoryFilter,
        favoritesOnly: _showFavoritesOnly,
        sortType: _sortType,
      );
      if (requestId != _requestId) return;
      _products = page.items;
      _hasMore = page.hasMore;
      // Count is secondary metadata: fetch it after the page is applied so a
      // slow count query can never delay (or, via a later assignment,
      // overwrite) the freshly loaded list.
      try {
        final count = await _repository.countProducts(
          searchQuery: _searchQuery,
          categoryId: _categoryFilter,
          favoritesOnly: _showFavoritesOnly,
        );
        if (requestId == _requestId) _totalCount = count;
      } catch (_) {
        // Keep the previous count; the list itself is already correct.
      }
    } catch (error) {
      if (requestId == _requestId) _error = error.toString();
    } finally {
      if (requestId == _requestId) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> loadMoreProducts() async {
    if (_isLoading || _isLoadingMore || !_hasMore) return;
    final requestId = _requestId;
    _isLoadingMore = true;
    notifyListeners();

    try {
      final page = await _repository.fetchProducts(
        limit: pageSize,
        offset: _products.length,
        searchQuery: _searchQuery,
        categoryId: _categoryFilter,
        favoritesOnly: _showFavoritesOnly,
        sortType: _sortType,
      );
      if (requestId != _requestId) return;
      _products.addAll(page.items);
      _hasMore = page.hasMore;
    } catch (error) {
      if (requestId == _requestId) _error = error.toString();
    } finally {
      if (requestId == _requestId) {
        _isLoadingMore = false;
        notifyListeners();
      }
    }
  }

  Future<void> setSearchQuery(String query) async {
    final normalized = query.trim();
    if (_searchQuery == normalized) return;
    _searchQuery = normalized;
    await loadProducts();
  }

  Future<void> setCategoryFilter(String? categoryId) async {
    if (_categoryFilter == categoryId) return;
    _categoryFilter = categoryId;
    await loadProducts();
  }

  Future<void> setSortType(ProductSortType type) async {
    if (_sortType == type) return;
    _sortType = type;
    await loadProducts();
  }

  Future<void> toggleFavoritesOnly() async {
    _showFavoritesOnly = !_showFavoritesOnly;
    await loadProducts();
  }

  Future<void> clearFilters() async {
    _searchQuery = '';
    _categoryFilter = null;
    _sortType = ProductSortType.recentlyAdded;
    _showFavoritesOnly = false;
    await loadProducts();
  }

  Product? getProductById(String id) {
    return _products.where((product) => product.id == id).firstOrNull;
  }

  Future<Product?> getProductByBarcode(String barcode) {
    return _repository.findByBarcode(barcode);
  }

  void clearError() {
    if (_error == null) return;
    _error = null;
    notifyListeners();
  }

  Future<bool> addProduct({
    required String name,
    required double price,
    String? barcode,
    String? description,
    required String categoryId,
    int? stockQuantity,
    String? imagePath,
  }) async {
    final now = DateTime.now();
    final product = Product(
      id: const Uuid().v4(),
      name: name.trim(),
      price: price,
      barcode: _normalizeBarcode(barcode),
      description: description,
      categoryId: categoryId,
      stockQuantity: stockQuantity,
      imagePath: imagePath,
      createdAt: now,
      updatedAt: now,
    );

    return _runMutation(() async {
      await _repository.insert(product);
      _insertIntoView(product);
    });
  }

  /// Trimmed, and empty means "no barcode" rather than an empty string, so a
  /// scan can never fail on invisible whitespace.
  static String? _normalizeBarcode(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    return trimmed;
  }

  Future<bool> updateProduct(Product product) async {
    final updated = product.copyWith(
      barcode: _normalizeBarcode(product.barcode),
      updatedAt: DateTime.now(),
    );
    return _runMutation(() async {
      await _repository.update(updated);
      _replaceInView(updated);
    });
  }

  Future<bool> deleteProduct(String id) async {
    return _runMutation(() async {
      await _repository.delete(id);
      _products.removeWhere((product) => product.id == id);
    });
  }

  Future<bool> toggleFavorite(String id) async {
    final product = await _findProduct(id);
    if (product == null) return false;
    return updateProduct(product.copyWith(isFavorite: !product.isFavorite));
  }

  Future<bool> duplicateProduct(String id, {String? copySuffix}) async {
    final product = await _findProduct(id);
    if (product == null) return false;
    final suffix = copySuffix ?? '(Copy)';
    return addProduct(
      name: '${product.name} $suffix',
      price: product.price,
      description: product.description,
      categoryId: product.categoryId,
      stockQuantity: product.stockQuantity,
      imagePath: product.imagePath,
    );
  }

  Future<bool> updatePrice(String id, double price) async {
    final product = await _findProduct(id);
    if (product == null) return false;
    return updateProduct(product.copyWith(price: price));
  }

  List<Product> getFavoriteProducts() {
    return _products.where((product) => product.isFavorite).toList();
  }

  Future<bool> updateStock(String id, int quantity) async {
    final product = await _findProduct(id);
    if (product == null) return false;
    return updateProduct(product.copyWith(stockQuantity: quantity));
  }

  Future<Product?> _findProduct(String id) async {
    return getProductById(id) ?? await _repository.findById(id);
  }

  /// True when the currently loaded list can accept an insert/replace without
  /// a refetch — i.e. no search, no filters, and newest-first ordering.
  bool get _isUnfilteredRecentView =>
      _searchQuery.isEmpty &&
      _categoryFilter == null &&
      !_showFavoritesOnly &&
      _sortType == ProductSortType.recentlyAdded;

  void _insertIntoView(Product product) {
    if (!_isUnfilteredRecentView) return;
    _products.insert(0, product);
  }

  void _replaceInView(Product product) {
    final index = _products.indexWhere((item) => item.id == product.id);
    if (index == -1) return;
    _products[index] = product;
  }

  /// Runs a write and keeps the visible list in sync without blanking it.
  /// The old version reloaded everything, which replaced the list with the
  /// loading skeleton and threw the scroll position back to the top.
  Future<bool> _runMutation(Future<void> Function() mutation) async {
    _error = null;
    try {
      await mutation();
      notifyListeners();
      return true;
    } catch (error) {
      _error = error.toString();
      notifyListeners();
      return false;
    }
  }
}
