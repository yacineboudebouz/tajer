import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:tajer/data/datasources/database_helper.dart';
import 'package:tajer/data/repositories/cart_repository.dart';
import 'package:tajer/data/repositories/product_repository.dart';
import 'package:tajer/providers/cart_provider.dart';
import 'package:tajer/providers/product_provider.dart';

/// Reproduces the POS scan chain without the camera:
/// create a product, look it up by barcode the way the scanner does, and put
/// it in the cart. If any step here fails, scanning cannot possibly work.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  final helper = DatabaseHelper.forTest(databaseName: 'scan_flow_test.db');
  late String databasePath;

  setUpAll(() async {
    databasePath = path.join(
      await databaseFactory.getDatabasesPath(),
      helper.databaseName,
    );
    await databaseFactory.deleteDatabase(databasePath);
    final db = await helper.database;
    await db.delete('cart_items');
    await db.delete('carts');
    await db.delete('products');
  });

  tearDownAll(() async {
    await helper.close();
    await databaseFactory.deleteDatabase(databasePath);
  });

  test('product created then scanned lands in the cart', () async {
    final products = ProductProvider(
      repository: ProductRepository(databaseHelper: helper),
    );
    final cart = CartProvider(
      repository: CartRepository(databaseHelper: helper),
      databaseHelper: helper,
    );
    await Future<void>.delayed(const Duration(milliseconds: 100));

    final created = await products.addProduct(
      name: 'Water bottle',
      price: 30,
      barcode: '6130000000012',
      categoryId: '',
    );
    expect(created, isTrue, reason: 'addProduct should report success');
    expect(products.error, isNull);

    // Exactly what _onBarcodeDetected does next.
    final scanned = await products.getProductByBarcode('6130000000012');
    expect(scanned, isNotNull, reason: 'the product must be found by barcode');

    final added = await cart.addProductToCart(scanned!);
    expect(added, isTrue, reason: 'scan add failed: ${cart.error}');
    final active = cart.activeCart;
    expect(active, isNotNull, reason: 'a cart should exist after adding');
    expect(active!.items, hasLength(1));
    expect(active.items.first.productName, 'Water bottle');
    expect(active.total, 30);
  });

  test('a barcode typed with stray whitespace is still scannable', () async {
    final products = ProductProvider(
      repository: ProductRepository(databaseHelper: helper),
    );
    await Future<void>.delayed(const Duration(milliseconds: 100));

    // What a scanner or a paste can leave in the form field.
    await products.addProduct(
      name: 'Biscuits',
      price: 60,
      barcode: ' 6130000000029 ',
      categoryId: '',
    );

    final scanned = await products.getProductByBarcode('6130000000029');
    expect(
      scanned,
      isNotNull,
      reason: 'trimming must not depend on how the code was entered',
    );
  });
}
