import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  final String databaseName;

  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal() : databaseName = 'sell_scan.db';

  /// Test-only constructor so tests can use an isolated database file.
  DatabaseHelper.forTest({this.databaseName = 'sell_scan_test.db'});

  static const int _databaseVersion = 3;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final path = join(await getDatabasesPath(), databaseName);
    return await openDatabase(
      path,
      version: _databaseVersion,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE categories (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT,
        createdAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE products (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        price REAL NOT NULL,
        barcode TEXT,
        description TEXT,
        categoryId TEXT,
        stockQuantity INTEGER,
        imagePath TEXT,
        isFavorite INTEGER DEFAULT 0,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        FOREIGN KEY (categoryId) REFERENCES categories(id) ON DELETE SET NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE carts (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        status INTEGER NOT NULL DEFAULT 0,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE cart_items (
        id TEXT PRIMARY KEY,
        cartId TEXT NOT NULL,
        productId TEXT NOT NULL,
        productName TEXT NOT NULL,
        unitPrice REAL NOT NULL,
        quantity INTEGER NOT NULL DEFAULT 1,
        isManualPrice INTEGER DEFAULT 0,
        manualItemName TEXT,
        FOREIGN KEY (cartId) REFERENCES carts(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE sales (
        id TEXT PRIMARY KEY,
        saleNumber INTEGER NOT NULL,
        totalAmount REAL NOT NULL,
        receivedAmount REAL NOT NULL,
        changeAmount REAL NOT NULL,
        status INTEGER NOT NULL DEFAULT 0,
        createdAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE sale_items (
        id TEXT PRIMARY KEY,
        saleId TEXT NOT NULL,
        productId TEXT NOT NULL,
        productName TEXT NOT NULL,
        unitPrice REAL NOT NULL,
        quantity INTEGER NOT NULL,
        subtotal REAL NOT NULL,
        isManualPrice INTEGER DEFAULT 0,
        manualItemName TEXT,
        FOREIGN KEY (saleId) REFERENCES sales(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE settings (
        id INTEGER PRIMARY KEY DEFAULT 1,
        locale TEXT DEFAULT 'en',
        themeMode INTEGER DEFAULT 2,
        currencySymbol TEXT DEFAULT 'DA',
        currencyPosition TEXT DEFAULT 'after',
        soundFeedback INTEGER DEFAULT 1,
        vibrationFeedback INTEGER DEFAULT 1,
        continuousScan INTEGER DEFAULT 0,
        autoBackup INTEGER DEFAULT 0,
        pinHash TEXT,
        lastBackupAt TEXT,
        shopName TEXT DEFAULT '',
        shopAddress TEXT DEFAULT '',
        shopPhone TEXT DEFAULT '',
        receiptFooter TEXT DEFAULT ''
      )
    ''');

    await db.insert('settings', {
      'id': 1,
      'locale': 'en',
      'themeMode': 2,
      'currencySymbol': 'DA',
      'currencyPosition': 'after',
      'soundFeedback': 1,
      'vibrationFeedback': 1,
      'continuousScan': 0,
      'autoBackup': 0,
      'shopName': '',
      'shopAddress': '',
      'shopPhone': '',
      'receiptFooter': '',
    });

    await db.execute('CREATE INDEX idx_products_barcode ON products(barcode)');
    await db.execute(
      'CREATE INDEX idx_products_category ON products(categoryId)',
    );
    await db.execute('CREATE INDEX idx_cart_items_cart ON cart_items(cartId)');
    await db.execute('CREATE INDEX idx_sales_created ON sales(createdAt)');
    await _createPerformanceIndexes(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute(
        "ALTER TABLE settings ADD COLUMN shopName TEXT DEFAULT ''",
      );
      await db.execute(
        "ALTER TABLE settings ADD COLUMN shopAddress TEXT DEFAULT ''",
      );
      await db.execute(
        "ALTER TABLE settings ADD COLUMN shopPhone TEXT DEFAULT ''",
      );
      await db.execute(
        "ALTER TABLE settings ADD COLUMN receiptFooter TEXT DEFAULT ''",
      );
    }
    if (oldVersion < 3) {
      await db.execute('''
        UPDATE products
        SET categoryId = NULL
        WHERE categoryId = ''
           OR categoryId NOT IN (SELECT id FROM categories)
      ''');
      await _createPerformanceIndexes(db);
    }
  }

  Future<void> _createPerformanceIndexes(DatabaseExecutor db) async {
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_products_created_id '
      'ON products(createdAt DESC, id DESC)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_products_favorite_created '
      'ON products(isFavorite, createdAt DESC)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_products_category_created '
      'ON products(categoryId, createdAt DESC)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_products_name_id '
      'ON products(name COLLATE NOCASE, id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_products_price_id '
      'ON products(price, id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_carts_status_created '
      'ON carts(status, createdAt DESC)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_sale_items_sale ON sale_items(saleId)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_sale_items_product '
      'ON sale_items(productId)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_sales_created_id '
      'ON sales(createdAt DESC, id DESC)',
    );
  }

  Future<void> close() async {
    final db = _database;
    _database = null;
    if (db != null) await db.close();
  }
}
