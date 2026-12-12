import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:tajer/data/datasources/database_helper.dart';
import 'package:tajer/data/repositories/product_repository.dart';
import 'package:tajer/providers/product_provider.dart';

/// Regression test: a product created during the current session must be
/// immediately visible to the POS scan flow (barcode lookup) without
/// restarting the app or refreshing the product list.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  final helper = DatabaseHelper.forTest(databaseName: 'product_scan_flow_test.db');
  late String databasePath;

  setUpAll(() async {
    databasePath = path.join(
      await databaseFactory.getDatabasesPath(),
      helper.databaseName,
    );
    await databaseFactory.deleteDatabase(databasePath);
  });

  tearDownAll(() async {
    await helper.close();
    await databaseFactory.deleteDatabase(databasePath);
  });

  test(
    'product added in-session is immediately scannable by barcode',
    () async {
      final provider = ProductProvider(
        repository: ProductRepository(databaseHelper: helper),
      );
      // Wait for the constructor's initial load to actually finish instead
      // of sleeping a fixed duration (flaky under parallel CI load).
      await Future.doWhile(() async {
        await Future<void>.delayed(const Duration(milliseconds: 10));
        return provider.isLoading;
      });

      await provider.addProduct(
        name: 'Fresh Product',
        price: 50,
        barcode: 'BC-999',
        categoryId: '',
      );

      expect(provider.error, isNull);
      expect(provider.products.map((p) => p.name), contains('Fresh Product'));

      // Simulates the POS scan -> ProductProvider.getProductByBarcode.
      final scanned = await provider.getProductByBarcode('BC-999');
      expect(scanned, isNotNull);
      expect(scanned!.name, 'Fresh Product');
    },
  );
}
