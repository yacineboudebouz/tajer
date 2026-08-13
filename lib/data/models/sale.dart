import 'package:equatable/equatable.dart';
import 'sale_item.dart';
import 'enums.dart';

class Sale extends Equatable {
  final String id;
  final int saleNumber;
  final double totalAmount;
  final double receivedAmount;
  final double changeAmount;
  final SaleStatus status;
  final List<SaleItem> items;
  final DateTime createdAt;

  const Sale({
    required this.id,
    required this.saleNumber,
    required this.totalAmount,
    required this.receivedAmount,
    required this.changeAmount,
    required this.status,
    required this.items,
    required this.createdAt,
  });

  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  Sale copyWith({
    String? id,
    int? saleNumber,
    double? totalAmount,
    double? receivedAmount,
    double? changeAmount,
    SaleStatus? status,
    List<SaleItem>? items,
    DateTime? createdAt,
  }) {
    return Sale(
      id: id ?? this.id,
      saleNumber: saleNumber ?? this.saleNumber,
      totalAmount: totalAmount ?? this.totalAmount,
      receivedAmount: receivedAmount ?? this.receivedAmount,
      changeAmount: changeAmount ?? this.changeAmount,
      status: status ?? this.status,
      items: items ?? this.items,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'saleNumber': saleNumber,
      'totalAmount': totalAmount,
      'receivedAmount': receivedAmount,
      'changeAmount': changeAmount,
      'status': status.index,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Sale.fromJson(Map<String, dynamic> json, {List<SaleItem>? items}) {
    return Sale(
      id: json['id'] as String,
      saleNumber: json['saleNumber'] as int,
      totalAmount: (json['totalAmount'] as num).toDouble(),
      receivedAmount: (json['receivedAmount'] as num).toDouble(),
      changeAmount: (json['changeAmount'] as num).toDouble(),
      status: SaleStatus.values[json['status'] as int],
      items: items ?? [],
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  @override
  List<Object?> get props => [
        id,
        saleNumber,
        totalAmount,
        receivedAmount,
        changeAmount,
        status,
        items,
        createdAt,
      ];
}