import 'package:flutter_test/flutter_test.dart';
import 'package:sell_scan/core/constants/app_constants.dart';
import 'package:sell_scan/data/models/cart.dart';
import 'package:sell_scan/data/models/cart_item.dart';
import 'package:sell_scan/data/models/enums.dart';
import 'package:sell_scan/data/models/sale_item.dart';

void main() {
  group('Other amounts', () {
    test('stay separate while contributing to the cart total', () {
      final items = [
        _otherCartItem(id: 'one', amount: 10),
        _otherCartItem(id: 'two', amount: 30),
        _otherCartItem(id: 'three', amount: 150),
      ];
      final cart = Cart(
        id: 'cart',
        name: 'Cart 1',
        status: CartStatus.active,
        items: items,
        createdAt: DateTime(2026),
        updatedAt: DateTime(2026),
      );

      expect(items.every((item) => item.isOtherAmount), isTrue);
      expect(items.map((item) => item.unitPrice), [10, 30, 150]);
      expect(cart.total, 190);
    });

    test('remain identifiable after conversion to a sale item', () {
      const item = SaleItem(
        id: 'sale-item',
        saleId: 'sale',
        productId: AppConstants.manualOtherProductId,
        productName: 'Other',
        unitPrice: 50,
        quantity: 1,
        subtotal: 50,
        isManualPrice: true,
        manualItemName: 'Other',
      );

      expect(item.isOtherAmount, isTrue);
      expect(SaleItem.fromJson(item.toJson()).isOtherAmount, isTrue);
    });
  });
}

CartItem _otherCartItem({required String id, required double amount}) {
  return CartItem(
    id: id,
    cartId: 'cart',
    productId: AppConstants.manualOtherProductId,
    productName: 'Other',
    unitPrice: amount,
    quantity: 1,
    isManualPrice: true,
    manualItemName: 'Other',
  );
}
