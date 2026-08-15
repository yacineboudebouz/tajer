import 'package:equatable/equatable.dart';

import '../../core/constants/app_constants.dart';

class CartItem extends Equatable {
  final String id;
  final String cartId;
  final String productId;
  final String productName;
  final double unitPrice;
  final int quantity;
  final bool isManualPrice;
  final String? manualItemName;

  const CartItem({
    required this.id,
    required this.cartId,
    required this.productId,
    required this.productName,
    required this.unitPrice,
    required this.quantity,
    this.isManualPrice = false,
    this.manualItemName,
  });

  double get subtotal => unitPrice * quantity;

  bool get isOtherAmount => productId == AppConstants.manualOtherProductId;

  CartItem copyWith({
    String? id,
    String? cartId,
    String? productId,
    String? productName,
    double? unitPrice,
    int? quantity,
    bool? isManualPrice,
    String? manualItemName,
  }) {
    return CartItem(
      id: id ?? this.id,
      cartId: cartId ?? this.cartId,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      unitPrice: unitPrice ?? this.unitPrice,
      quantity: quantity ?? this.quantity,
      isManualPrice: isManualPrice ?? this.isManualPrice,
      manualItemName: manualItemName ?? this.manualItemName,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'cartId': cartId,
      'productId': productId,
      'productName': productName,
      'unitPrice': unitPrice,
      'quantity': quantity,
      'isManualPrice': isManualPrice ? 1 : 0,
      'manualItemName': manualItemName,
    };
  }

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      id: json['id'] as String,
      cartId: json['cartId'] as String,
      productId: json['productId'] as String,
      productName: json['productName'] as String,
      unitPrice: (json['unitPrice'] as num).toDouble(),
      quantity: json['quantity'] as int,
      isManualPrice: json['isManualPrice'] == 1,
      manualItemName: json['manualItemName'] as String?,
    );
  }

  @override
  List<Object?> get props => [
    id,
    cartId,
    productId,
    productName,
    unitPrice,
    quantity,
    isManualPrice,
    manualItemName,
  ];
}
