import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;
import 'package:tajer/data/datasources/database_helper.dart';
import 'package:tajer/data/models/cart.dart';
import 'package:tajer/data/models/cart_item.dart';
import 'package:tajer/data/models/enums.dart';
import 'package:tajer/data/models/product.dart';
import 'package:tajer/data/repositories/cart_repository.dart';
import 'package:tajer/data/repositories/product_repository.dart';
import 'package:tajer/data/repositories/sales_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  final helper = DatabaseHelper();
  late Database database;
  late String databasePath;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    databasePath = path.join(
      await databaseFactory.getDatabasesPath(),
      'sell_scan.db',
    );
    await databaseFactory.deleteDatabase(databasePath);
    database = await helper.database;
  });

  setUp(() async {
    await database.delete('sale_items');
    await database.delete('sales');
    await database.delete('cart_items');
    await database.delete('carts');
    await database.delete('products');
    await database.delete('categories');
  });

  tearDownAll(() async {
    await helper.close();
    await databaseFactory.deleteDatabase(databasePath);
  });

  test('database enables foreign keys and performance indexes', () async {
    final foreignKeys = await database.rawQuery('PRAGMA foreign_keys');
    final indexes = await database.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'index'",
    );
    final indexNames = indexes.map((row) => row['name']).toSet();

    expect(foreignKeys.first.values.first, 1);
    expect(indexNames, contains('idx_sale_items_sale'));
    expect(indexNames, contains('idx_sales_created_id'));
    expect(indexNames, contains('idx_products_category_created'));
  });

  test(
    'product repository fetches filtered pages and indexed barcodes',
    () async {
      final batch = database.batch();
      for (var index = 0; index < 75; index++) {
        batch.insert('products', _product(index).toJson());
      }
      await batch.commit(noResult: true);
      final repository = ProductRepository(databaseHelper: helper);

      final first = await repository.fetchProducts(limit: 50, offset: 0);
      final second = await repository.fetchProducts(limit: 50, offset: 50);
      final favoritePage = await repository.fetchProducts(
        limit: 50,
        offset: 0,
        favoritesOnly: true,
      );
      final barcodeProduct = await repository.findByBarcode('code-42');

      expect(first.items, hasLength(50));
      expect(first.hasMore, isTrue);
      expect(second.items, hasLength(25));
      expect(second.hasMore, isFalse);
      expect(favoritePage.items.every((product) => product.isFavorite), isTrue);
      expect(barcodeProduct?.id, 'product-42');
    },
  );

  test('sales repository uses cursor pages and database aggregates', () async {
    final repository = SalesRepository(databaseHelper: helper);
    for (var index = 0; index < 35; index++) {
      await repository.createSale(_cart(index), 20);
    }

    final first = await repository.fetchSalesPage(limit: 30);
    final second = await repository.fetchSalesPage(
      limit: 30,
      before: first.items.last,
    );
    final summary = await repository.fetchSummary();
    final ids = [
      ...first.items,
      ...second.items,
    ].map((sale) => sale.id).toSet();

    expect(first.items, hasLength(30));
    expect(first.hasMore, isTrue);
    expect(second.items, hasLength(5));
    expect(second.hasMore, isFalse);
    expect(ids, hasLength(35));
    expect(first.items.every((sale) => sale.items.length == 1), isTrue);
    expect(summary.totalSalesCount, 35);
    expect(summary.todayRevenue, 350);
    expect(summary.dailySales, hasLength(7));
    expect(summary.dailySales.last.revenue, 350);
    expect(summary.dailySales.last.salesCount, 35);
    expect(summary.topProducts.single.quantity, 35);
  });

  test('cart repository loads active carts and items in batches', () async {
    final active = _cart(1);
    final completed = _cart(2).copyWith(status: CartStatus.completed);
    await database.insert('carts', active.toJson());
    await database.insert('carts', completed.toJson());
    await database.insert('cart_items', active.items.single.toJson());
    await database.insert('cart_items', completed.items.single.toJson());

    final carts = await CartRepository(
      databaseHelper: helper,
    ).fetchActiveCarts();

    expect(carts, hasLength(1));
    expect(carts.single.id, active.id);
    expect(carts.single.items, hasLength(1));
  });
}

Product _product(int index) {
  final createdAt = DateTime(2026, 1, 1).add(Duration(minutes: index));
  return Product(
    id: 'product-$index',
    name: 'Product $index',
    price: index.toDouble(),
    barcode: 'code-$index',
    categoryId: '',
    isFavorite: index.isEven,
    createdAt: createdAt,
    updatedAt: createdAt,
  );
}

Cart _cart(int index) {
  final cartId = 'cart-$index';
  final now = DateTime(2026, 1, 1).add(Duration(minutes: index));
  return Cart(
    id: cartId,
    name: 'Cart $index',
    status: CartStatus.active,
    items: [
      CartItem(
        id: 'cart-item-$index',
        cartId: cartId,
        productId: 'product',
        productName: 'Product',
        unitPrice: 10,
        quantity: 1,
      ),
    ],
    createdAt: now,
    updatedAt: now,
  );
}
