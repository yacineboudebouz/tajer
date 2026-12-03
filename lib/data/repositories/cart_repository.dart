import '../datasources/database_helper.dart';
import '../models/cart.dart';
import '../models/cart_item.dart';
import '../models/enums.dart';

class CartRepository {
  final DatabaseHelper _databaseHelper;

  CartRepository({DatabaseHelper? databaseHelper})
    : _databaseHelper = databaseHelper ?? DatabaseHelper();

  Future<List<Cart>> fetchActiveCarts() async {
    final db = await _databaseHelper.database;
    final cartRows = await db.query(
      'carts',
      where: 'status = ?',
      whereArgs: [CartStatus.active.index],
      orderBy: 'createdAt DESC',
    );
    // A growable list: callers store this and mutate it later.
    if (cartRows.isEmpty) return <Cart>[];

    final cartIds = cartRows.map((row) => row['id'] as String).toList();
    final placeholders = List.filled(cartIds.length, '?').join(',');
    final itemRows = await db.query(
      'cart_items',
      where: 'cartId IN ($placeholders)',
      whereArgs: cartIds,
    );
    final itemsByCart = <String, List<CartItem>>{};
    for (final row in itemRows) {
      final item = CartItem.fromJson(row);
      itemsByCart.putIfAbsent(item.cartId, () => []).add(item);
    }

    return cartRows.map((row) {
      final id = row['id'] as String;
      return Cart.fromJson(row, items: itemsByCart[id] ?? <CartItem>[]);
    }).toList();
  }
}
