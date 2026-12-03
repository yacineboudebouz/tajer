import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../data/models/cart.dart';
import '../data/models/cart_item.dart';
import '../data/models/product.dart';
import '../data/models/enums.dart';
import '../core/constants/app_constants.dart';
import '../data/datasources/database_helper.dart';
import '../data/repositories/cart_repository.dart';

class CartProvider extends ChangeNotifier {
  final CartRepository _repository;
  final DatabaseHelper _databaseHelper;
  List<Cart> _carts = [];
  String? _activeCartId;
  bool _isLoading = false;

  /// Bumped by every local mutation. [loadCarts] runs in the background, and
  /// without this a slow first load could land after a cart was created and
  /// wipe it — which made the first scan of a session silently do nothing.
  int _revision = 0;

  /// Last failure, so the UI can say what went wrong instead of nothing.
  String? _error;

  List<Cart> get carts =>
      _carts.where((c) => c.status == CartStatus.active).toList();
  Cart? get activeCart =>
      _carts.where((c) => c.id == _activeCartId).firstOrNull;
  bool get isLoading => _isLoading;
  String? get error => _error;

  int get cartCount => carts.length;

  CartProvider({CartRepository? repository, DatabaseHelper? databaseHelper})
    : _databaseHelper = databaseHelper ?? DatabaseHelper(),
      _repository =
          repository ?? CartRepository(databaseHelper: databaseHelper) {
    loadCarts();
  }

  Future<void> loadCarts() async {
    final revisionAtStart = _revision;
    _isLoading = true;
    notifyListeners();

    try {
      final loaded = await _repository.fetchActiveCarts();
      // A cart was created or changed while this query was in flight; the
      // result is already out of date, so keep the local state.
      if (revisionAtStart == _revision) {
        // Copy: never adopt a list we might not be allowed to mutate.
        _carts = List<Cart>.of(loaded);
        final activeStillExists = _carts.any(
          (cart) => cart.id == _activeCartId,
        );
        if (!activeStillExists) {
          _activeCartId = _carts.firstOrNull?.id;
        }
      }
    } catch (error) {
      _error = error.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  void setActiveCart(String cartId) {
    _activeCartId = cartId;
    notifyListeners();
  }

  Future<bool> createCart({String? name}) async {
    _error = null;
    final now = DateTime.now();
    final cartNumber = _carts.length + 1;
    final cart = Cart(
      id: const Uuid().v4(),
      name: name ?? 'Cart $cartNumber',
      status: CartStatus.active,
      items: [],
      createdAt: now,
      updatedAt: now,
    );

    try {
      final db = await _databaseHelper.database;
      await db.insert('carts', cart.toJson());
      _carts.insert(0, cart);
      _activeCartId = cart.id;
      _revision++;
      notifyListeners();
      return true;
    } catch (error) {
      _error = error.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> renameCart(String cartId, String newName) async {
    final index = _carts.indexWhere((c) => c.id == cartId);
    if (index == -1) return;

    final updated = _carts[index].copyWith(
      name: newName,
      updatedAt: DateTime.now(),
    );

    try {
      final db = await _databaseHelper.database;
      await db.update(
        'carts',
        updated.toJson(),
        where: 'id = ?',
        whereArgs: [cartId],
      );
      _carts[index] = updated;
      notifyListeners();
    } catch (_) {}
  }

  /// Returns false when the item could not be added, so the caller can say so
  /// rather than failing silently.
  Future<bool> addProductToCart(Product product, {int quantity = 1}) async {
    _error = null;

    var cart = activeCart;
    if (cart == null) {
      final created = await createCart();
      if (!created) return false;
      cart = activeCart;
    }
    if (cart == null) return false;

    final cartId = cart.id;
    final existingIndex = cart.items.indexWhere(
      (item) => item.productId == product.id && !item.isManualPrice,
    );

    try {
      final db = await _databaseHelper.database;

      if (existingIndex != -1) {
        final existingItem = cart.items[existingIndex];
        final updatedItem = existingItem.copyWith(
          quantity: existingItem.quantity + quantity,
        );
        await db.update(
          'cart_items',
          updatedItem.toJson(),
          where: 'id = ?',
          whereArgs: [existingItem.id],
        );

        final cartIndex = _carts.indexWhere((c) => c.id == cartId);
        if (cartIndex != -1) {
          final items = List<CartItem>.from(_carts[cartIndex].items);
          items[existingIndex] = updatedItem;
          _carts[cartIndex] = _carts[cartIndex].copyWith(
            items: items,
            updatedAt: DateTime.now(),
          );
        }
      } else {
        final newItem = CartItem(
          id: const Uuid().v4(),
          cartId: cartId,
          productId: product.id,
          productName: product.name,
          unitPrice: product.price,
          quantity: quantity,
        );
        await db.insert('cart_items', newItem.toJson());

        final cartIndex = _carts.indexWhere((c) => c.id == cartId);
        if (cartIndex != -1) {
          final items = List<CartItem>.from(_carts[cartIndex].items);
          items.add(newItem);
          _carts[cartIndex] = _carts[cartIndex].copyWith(
            items: items,
            updatedAt: DateTime.now(),
          );
        }
      }
      _revision++;
      notifyListeners();
      return true;
    } catch (error) {
      _error = error.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> addManualPriceItem({
    required String name,
    required double price,
    int quantity = 1,
    String productId = 'manual',
  }) async {
    _error = null;

    var cart = activeCart;
    if (cart == null) {
      final created = await createCart();
      if (!created) return false;
      cart = activeCart;
    }
    if (cart == null) return false;

    final cartId = cart.id;

    final newItem = CartItem(
      id: const Uuid().v4(),
      cartId: cartId,
      productId: productId,
      productName: name,
      unitPrice: price,
      quantity: quantity,
      isManualPrice: true,
      manualItemName: name,
    );

    try {
      final db = await _databaseHelper.database;
      await db.insert('cart_items', newItem.toJson());

      final cartIndex = _carts.indexWhere((c) => c.id == cartId);
      if (cartIndex != -1) {
        final items = List<CartItem>.from(_carts[cartIndex].items);
        items.add(newItem);
        _carts[cartIndex] = _carts[cartIndex].copyWith(
          items: items,
          updatedAt: DateTime.now(),
        );
      }
      _revision++;
      notifyListeners();
      return true;
    } catch (error) {
      _error = error.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> addOtherAmount({
    required double amount,
    required String displayName,
  }) async {
    if (!amount.isFinite || amount <= 0) return;
    await addManualPriceItem(
      name: displayName,
      price: amount,
      productId: AppConstants.manualOtherProductId,
    );
  }

  Future<void> updateItemQuantity(String itemId, int quantity) async {
    if (quantity < 1) {
      await removeItem(itemId);
      return;
    }

    final cartIndex = _carts.indexWhere((c) => c.id == _activeCartId);
    if (cartIndex == -1) return;

    final itemIndex = _carts[cartIndex].items.indexWhere((i) => i.id == itemId);
    if (itemIndex == -1) return;

    final updatedItem = _carts[cartIndex].items[itemIndex].copyWith(
      quantity: quantity,
    );

    try {
      final db = await _databaseHelper.database;
      await db.update(
        'cart_items',
        updatedItem.toJson(),
        where: 'id = ?',
        whereArgs: [itemId],
      );

      final items = List<CartItem>.from(_carts[cartIndex].items);
      items[itemIndex] = updatedItem;
      _carts[cartIndex] = _carts[cartIndex].copyWith(
        items: items,
        updatedAt: DateTime.now(),
      );
      notifyListeners();
    } catch (_) {}
  }

  Future<void> removeItem(String itemId) async {
    try {
      final db = await _databaseHelper.database;
      await db.delete('cart_items', where: 'id = ?', whereArgs: [itemId]);

      final cartIndex = _carts.indexWhere((c) => c.id == _activeCartId);
      if (cartIndex != -1) {
        final items = List<CartItem>.from(_carts[cartIndex].items);
        items.removeWhere((i) => i.id == itemId);
        _carts[cartIndex] = _carts[cartIndex].copyWith(
          items: items,
          updatedAt: DateTime.now(),
        );
      }
      notifyListeners();
    } catch (_) {}
  }

  Future<void> clearCart(String cartId) async {
    try {
      final db = await _databaseHelper.database;
      await db.delete('cart_items', where: 'cartId = ?', whereArgs: [cartId]);

      final index = _carts.indexWhere((c) => c.id == cartId);
      if (index != -1) {
        _carts[index] = _carts[index].copyWith(
          items: [],
          updatedAt: DateTime.now(),
        );
      }
      notifyListeners();
    } catch (_) {}
  }

  Future<void> clearActiveCart() async {
    if (activeCart != null) {
      await clearCart(activeCart!.id);
    }
  }

  Future<void> closeCart(String cartId) async {
    final index = _carts.indexWhere((c) => c.id == cartId);
    if (index == -1) return;

    final updated = _carts[index].copyWith(
      status: CartStatus.completed,
      updatedAt: DateTime.now(),
    );

    try {
      final db = await _databaseHelper.database;
      await db.update(
        'carts',
        updated.toJson(),
        where: 'id = ?',
        whereArgs: [cartId],
      );
      _carts.removeAt(index);

      if (_activeCartId == cartId) {
        _activeCartId = _carts.firstOrNull?.id;
      }
      notifyListeners();
    } catch (_) {}
  }

  Future<void> deleteCart(String cartId) async {
    try {
      final db = await _databaseHelper.database;
      await db.delete('cart_items', where: 'cartId = ?', whereArgs: [cartId]);
      await db.delete('carts', where: 'id = ?', whereArgs: [cartId]);

      _carts.removeWhere((c) => c.id == cartId);

      if (_activeCartId == cartId) {
        _activeCartId = _carts.isNotEmpty ? _carts.first.id : null;
      }
      notifyListeners();
    } catch (_) {}
  }

  double getActiveCartTotal() {
    return activeCart?.total ?? 0;
  }

  int getActiveCartItemCount() {
    return activeCart?.itemCount ?? 0;
  }
}
