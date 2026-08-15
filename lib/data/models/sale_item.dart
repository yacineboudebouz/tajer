import 'package:equatable/equatable.dart';

import '../../core/constants/app_constants.dart';

class SaleItem extends Equatable {
  final String id;
  final String saleId;
  final String productId;
  final String productName;
  final double unitPrice;
  final int quantity;
  final double subtotal;
  final bool isManualPrice;
  final String? manualItemName;

  const SaleItem({
    required this.id,
    required this.saleId,
    required this.productId,
    required this.productName,
    required this.unitPrice,
    required this.quantity,
    required this.subtotal,
    this.isManualPrice = false,
    this.manualItemName,
  });

  bool get isOtherAmount => productId == AppConstants.manualOtherProductId;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'saleId': saleId,
      'productId': productId,
      'productName': productName,
      'unitPrice': unitPrice,
      'quantity': quantity,
      'subtotal': subtotal,
      'isManualPrice': isManualPrice ? 1 : 0,
      'manualItemName': manualItemName,
    };
  }

  factory SaleItem.fromJson(Map<String, dynamic> json) {
    return SaleItem(
      id: json['id'] as String,
      saleId: json['saleId'] as String,
      productId: json['productId'] as String,
      productName: json['productName'] as String,
      unitPrice: (json['unitPrice'] as num).toDouble(),
      quantity: json['quantity'] as int,
      subtotal: (json['subtotal'] as num).toDouble(),
      isManualPrice: json['isManualPrice'] == 1,
      manualItemName: json['manualItemName'] as String?,
    );
  }

  @override
  List<Object?> get props => [
    id,
    saleId,
    productId,
    productName,
    unitPrice,
    quantity,
    subtotal,
    isManualPrice,
    manualItemName,
  ];
}
