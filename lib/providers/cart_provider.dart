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
  List<Cart> _carts = [];
  String? _activeCartId;
  bool _isLoading = false;

  List<Cart> get carts =>
      _carts.where((c) => c.status == CartStatus.active).toList();
  Cart? get activeCart =>
      _carts.where((c) => c.id == _activeCartId).firstOrNull;
  bool get isLoading => _isLoading;

  int get cartCount => carts.length;

  CartProvider({CartRepository? repository})
    : _repository = repository ?? CartRepository() {
    loadCarts();
  }

  Future<void> loadCarts() async {
    _isLoading = true;
    notifyListeners();

    try {
      _carts = await _repository.fetchActiveCarts();
      final activeStillExists = _carts.any((cart) => cart.id == _activeCartId);
      if (!activeStillExists) {
        _activeCartId = _carts.firstOrNull?.id;
      }
    } catch (_) {}

    _isLoading = false;
    notifyListeners();
  }

  void setActiveCart(String cartId) {
    _activeCartId = cartId;
    notifyListeners();
  }

  Future<void> createCart({String? name}) async {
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
      final db = await DatabaseHelper().database;
      await db.insert('carts', cart.toJson());
      _carts.insert(0, cart);
      _activeCartId = cart.id;
      notifyListeners();
    } catch (_) {}
  }

  Future<void> renameCart(String cartId, String newName) async {
    final index = _carts.indexWhere((c) => c.id == cartId);
    if (index == -1) return;

    final updated = _carts[index].copyWith(
      name: newName,
      updatedAt: DateTime.now(),
    );

    try {
      final db = await DatabaseHelper().database;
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

  Future<void> addProductToCart(Product product, {int quantity = 1}) async {
    if (activeCart == null) {
      await createCart();
    }

    final cartId = activeCart!.id;
    final existingIndex = activeCart!.items.indexWhere(
      (item) => item.productId == product.id && !item.isManualPrice,
    );

    try {
      final db = await DatabaseHelper().database;

      if (existingIndex != -1) {
        final existingItem = activeCart!.items[existingIndex];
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
      notifyListeners();
    } catch (_) {}
  }

  Future<void> addManualPriceItem({
    required String name,
    required double price,
    int quantity = 1,
    String productId = 'manual',
  }) async {
    if (activeCart == null) {
      await createCart();
    }

    final cartId = activeCart!.id;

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
      final db = await DatabaseHelper().database;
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
      notifyListeners();
    } catch (_) {}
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
      final db = await DatabaseHelper().database;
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
      final db = await DatabaseHelper().database;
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
      final db = await DatabaseHelper().database;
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
      final db = await DatabaseHelper().database;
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
      final db = await DatabaseHelper().database;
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
