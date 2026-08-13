import 'package:equatable/equatable.dart';
import 'cart_item.dart';
import '../models/enums.dart';

class Cart extends Equatable {
  final String id;
  final String name;
  final CartStatus status;
  final List<CartItem> items;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Cart({
    required this.id,
    required this.name,
    required this.status,
    required this.items,
    required this.createdAt,
    required this.updatedAt,
  });

  double get total => items.fold(0, (sum, item) => sum + item.subtotal);

  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  Cart copyWith({
    String? id,
    String? name,
    CartStatus? status,
    List<CartItem>? items,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Cart(
      id: id ?? this.id,
      name: name ?? this.name,
      status: status ?? this.status,
      items: items ?? this.items,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'status': status.index,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Cart.fromJson(Map<String, dynamic> json, {List<CartItem>? items}) {
    return Cart(
      id: json['id'] as String,
      name: json['name'] as String,
      status: CartStatus.values[json['status'] as int],
      items: items ?? [],
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  @override
  List<Object?> get props => [id, name, status, items, createdAt, updatedAt];
}