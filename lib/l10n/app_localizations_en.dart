// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Tajer';

  @override
  String get splashTagline => 'Scan. Sell. Track.';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get quickActions => 'Quick Actions';

  @override
  String get pos => 'POS';

  @override
  String get products => 'Products';

  @override
  String get sales => 'Sales';

  @override
  String get statistics => 'Statistics';

  @override
  String get allTimeSales => 'All-time transactions';

  @override
  String saleCountLabel(int count) {
    return '$count sales';
  }

  @override
  String get dailyRevenue => 'Daily revenue';

  @override
  String get lastSevenDays => 'Last 7 days';

  @override
  String get averageSale => 'Average sale';

  @override
  String get salesToday => 'Sales today';

  @override
  String get refreshData => 'Refresh data';

  @override
  String get settings => 'Settings';

  @override
  String get search => 'Search';

  @override
  String get searchProducts => 'Search products...';

  @override
  String get searchSales => 'Search sales...';

  @override
  String get add => 'Add';

  @override
  String get edit => 'Edit';

  @override
  String get delete => 'Delete';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get clear => 'Clear';

  @override
  String get close => 'Close';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get ok => 'OK';

  @override
  String get loading => 'Loading...';

  @override
  String get noData => 'No data';

  @override
  String get error => 'Error';

  @override
  String get success => 'Success';

  @override
  String get product => 'Product';

  @override
  String get productsTitle => 'Products';

  @override
  String get addProduct => 'Add Product';

  @override
  String get editProduct => 'Edit Product';

  @override
  String get deleteProduct => 'Delete Product';

  @override
  String get productName => 'Product Name';

  @override
  String get productNameHint => 'Enter product name';

  @override
  String get barcode => 'Barcode';

  @override
  String get barcodeHint => 'Enter or scan barcode';

  @override
  String get scanBarcode => 'Scan Barcode';

  @override
  String get price => 'Price';

  @override
  String get priceHint => 'Enter price';

  @override
  String get category => 'Category';

  @override
  String get selectCategory => 'Select Category';

  @override
  String get description => 'Description';

  @override
  String get descriptionHint => 'Enter description (optional)';

  @override
  String get stock => 'Stock';

  @override
  String get stockHint => 'Enter stock quantity (optional)';

  @override
  String get image => 'Image';

  @override
  String get selectImage => 'Select Image';

  @override
  String get removeImage => 'Remove Image';

  @override
  String get favorites => 'Favorites';

  @override
  String get allProducts => 'All Products';

  @override
  String get noProducts => 'No products yet';

  @override
  String get addFirstProduct => 'Add your first product';

  @override
  String get duplicateProduct => 'Duplicate Product';

  @override
  String get quickPriceUpdate => 'Quick Price Update';

  @override
  String get categoryTitle => 'Categories';

  @override
  String get addCategory => 'Add Category';

  @override
  String get editCategory => 'Edit Category';

  @override
  String get deleteCategory => 'Delete Category';

  @override
  String get categoryName => 'Category Name';

  @override
  String get noCategory => 'No Category';

  @override
  String get noCategories => 'No categories yet';

  @override
  String get uncategorized => 'Uncategorized';

  @override
  String get cart => 'Cart';

  @override
  String get carts => 'Carts';

  @override
  String cartItems(int count) {
    return '$count items';
  }

  @override
  String get cartTotal => 'Total';

  @override
  String get newCart => 'New Cart';

  @override
  String get switchCart => 'Switch Cart';

  @override
  String get renameCart => 'Rename Cart';

  @override
  String get closeCart => 'Close Cart';

  @override
  String get clearCart => 'Clear Cart';

  @override
  String get cartName => 'Cart Name';

  @override
  String get cartNameHint => 'e.g., Customer 1, Table 2';

  @override
  String get emptyCart => 'Cart is empty';

  @override
  String get addProductsToCart => 'Scan or search products to add';

  @override
  String get quantity => 'Quantity';

  @override
  String get unitPrice => 'Unit Price';

  @override
  String get subtotal => 'Subtotal';

  @override
  String get increaseQuantity => 'Increase';

  @override
  String get decreaseQuantity => 'Decrease';

  @override
  String get removeItem => 'Remove Item';

  @override
  String get manualPrice => 'Manual Price';

  @override
  String get addManualItem => 'Add Manual Item';

  @override
  String get itemName => 'Item Name';

  @override
  String get itemNameHint => 'e.g., Eggs, Bread';

  @override
  String get amount => 'Amount';

  @override
  String get amountHint => 'Enter amount';

  @override
  String get other => 'Other';

  @override
  String get otherAmount => 'Other amount';

  @override
  String get otherAmountTitle => 'Add other amounts';

  @override
  String get otherAmountDescription =>
      'Enter each amount separately. They stay grouped in the cart.';

  @override
  String otherAmountsCount(int count) {
    return '$count amounts';
  }

  @override
  String get addAmount => 'Add amount';

  @override
  String get doneAdding => 'Done adding';

  @override
  String get enteredAmounts => 'Entered amounts';

  @override
  String get pay => 'Pay';

  @override
  String get payment => 'Payment';

  @override
  String get paymentTitle => 'Payment';

  @override
  String get totalAmount => 'Total Amount';

  @override
  String get received => 'Received';

  @override
  String get receivedHint => 'Enter amount received';

  @override
  String get change => 'Change';

  @override
  String get confirmPayment => 'Confirm Payment';

  @override
  String get cancelPayment => 'Cancel Payment';

  @override
  String get paymentSuccess => 'Payment successful';

  @override
  String get insufficientAmount => 'Insufficient amount';

  @override
  String get exactAmount => 'Exact';

  @override
  String get quickAdd => 'Quick add';

  @override
  String get sale => 'Sale';

  @override
  String get salesTitle => 'Sales History';

  @override
  String get saleDetails => 'Sale Details';

  @override
  String get saleDate => 'Date';

  @override
  String get saleTime => 'Time';

  @override
  String get saleItems => 'Items';

  @override
  String get saleTotal => 'Total';

  @override
  String get noSales => 'No sales yet';

  @override
  String get firstSale => 'Your first sale will appear here';

  @override
  String saleNumber(int number) {
    return 'Sale #$number';
  }

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get thisWeek => 'This Week';

  @override
  String get thisMonth => 'This Month';

  @override
  String get revenue => 'Revenue';

  @override
  String get todayRevenue => 'Today\'s Revenue';

  @override
  String get weekRevenue => 'Weekly Revenue';

  @override
  String get monthRevenue => 'Monthly Revenue';

  @override
  String get salesCount => 'Sales Count';

  @override
  String get topProducts => 'Top Products';

  @override
  String get noStatistics => 'No statistics available';

  @override
  String get noSalesData => 'No sales data';

  @override
  String soldCount(int count) {
    return '$count sold';
  }

  @override
  String get import => 'Import';

  @override
  String get export => 'Export';

  @override
  String get importProducts => 'Import Products';

  @override
  String get exportProducts => 'Export Products';

  @override
  String get fullBackup => 'Full Backup';

  @override
  String get restoreBackup => 'Restore Backup';

  @override
  String get importSuccess => 'Import successful';

  @override
  String get exportSuccess => 'Export successful';

  @override
  String get restoreSuccess => 'Restore successful';

  @override
  String get importError => 'Import failed';

  @override
  String get exportError => 'Export failed';

  @override
  String get restoreError => 'Restore failed';

  @override
  String get mergeData => 'Merge with existing';

  @override
  String get replaceData => 'Replace all data';

  @override
  String get share => 'Share';

  @override
  String get backup => 'Backup';

  @override
  String get backupTitle => 'Backup & Restore';

  @override
  String get createBackup => 'Create Backup';

  @override
  String get autoBackup => 'Auto Backup';

  @override
  String get lastBackup => 'Last Backup';

  @override
  String get noBackups => 'No backups yet';

  @override
  String get restore => 'Restore';

  @override
  String get deleteBackup => 'Delete Backup';

  @override
  String get backupSuccess => 'Backup created';

  @override
  String get deleteBackupConfirm => 'Delete this backup?';

  @override
  String get restoreWarning => 'This will replace ALL current data. Continue?';

  @override
  String get importReplaceWarning => 'Replace all existing products?';

  @override
  String get pickFile => 'Pick a file';

  @override
  String get invalidFile => 'Invalid or unreadable file';

  @override
  String importedCount(int count) {
    return '$count products imported';
  }

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get french => 'French';

  @override
  String get arabic => 'Arabic';

  @override
  String get theme => 'Theme';

  @override
  String get lightTheme => 'Light';

  @override
  String get darkTheme => 'Dark';

  @override
  String get systemTheme => 'System';

  @override
  String get currency => 'Currency';

  @override
  String get currencySymbol => 'Currency Symbol';

  @override
  String get shopInfo => 'Shop Information';

  @override
  String get shopAndReceipt => 'Shop & Receipt';

  @override
  String get shopInfoSubtitle => 'Store identity and receipt details';

  @override
  String get businessDetails => 'Business details';

  @override
  String get receiptMessage => 'Receipt message';

  @override
  String get receiptPreview => 'Receipt preview';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get shopInformationSaved => 'Shop information saved';

  @override
  String get shopName => 'Shop Name';

  @override
  String get shopNameHint => 'e.g., My Mini Market';

  @override
  String get shopAddress => 'Address';

  @override
  String get shopAddressHint => 'Street, city...';

  @override
  String get shopPhone => 'Phone';

  @override
  String get shopPhoneHint => 'e.g., 0555 12 34 56';

  @override
  String get receiptFooter => 'Receipt Footer';

  @override
  String get receiptFooterHint => 'Thank-you message on receipts';

  @override
  String get receipt => 'Receipt';

  @override
  String get shareReceipt => 'Share Receipt';

  @override
  String get receiptSaved => 'Receipt saved';

  @override
  String get done => 'Done';

  @override
  String get scanner => 'Scanner';

  @override
  String get scannerSettings => 'Scanner Settings';

  @override
  String get soundFeedback => 'Sound Feedback';

  @override
  String get vibrationFeedback => 'Vibration Feedback';

  @override
  String get continuousScan => 'Continuous Scanning';

  @override
  String get flashlight => 'Flashlight';

  @override
  String get cameraPermissionDenied => 'Camera permission denied';

  @override
  String get unknownBarcode => 'Unknown barcode';

  @override
  String get security => 'Security';

  @override
  String get pinLock => 'PIN Lock';

  @override
  String get setPin => 'Set PIN';

  @override
  String get changePin => 'Change PIN';

  @override
  String get enterPin => 'Enter PIN';

  @override
  String get confirmPin => 'Confirm PIN';

  @override
  String get pinMismatch => 'PINs do not match';

  @override
  String get wrongPin => 'Wrong PIN';

  @override
  String get pinSet => 'PIN set successfully';

  @override
  String get pinRemoved => 'PIN removed';

  @override
  String get deleteConfirm => 'Are you sure?';

  @override
  String get deleteProductConfirm => 'Delete this product?';

  @override
  String get deleteCategoryConfirm => 'Delete this category?';

  @override
  String get clearCartConfirm => 'Clear all items from cart?';

  @override
  String get unsavedChanges => 'You have unsaved changes';

  @override
  String get discardChanges => 'Discard changes?';

  @override
  String get productAdded => 'Product added to cart';

  @override
  String get productRemoved => 'Product removed';

  @override
  String get cartCleared => 'Cart cleared';

  @override
  String get categoryCreated => 'Category created';

  @override
  String get categoryUpdated => 'Category updated';

  @override
  String get categoryDeleted => 'Category deleted';

  @override
  String get productCreated => 'Product created';

  @override
  String get productUpdated => 'Product updated';

  @override
  String get productDeleted => 'Product deleted';

  @override
  String get requiredField => 'This field is required';

  @override
  String get invalidPrice => 'Invalid price';

  @override
  String get invalidNumber => 'Invalid number';

  @override
  String minValue(num value) {
    return 'Minimum value is $value';
  }

  @override
  String noResults(String query) {
    return 'No matches for \"$query\"';
  }

  @override
  String get saveFailed => 'Could not save. Please try again.';

  @override
  String get deleteFailed => 'Could not delete. Please try again.';

  @override
  String get favoritesOnly => 'Favourites only';

  @override
  String itemsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
      zero: 'No items',
    );
    return '$_temp0';
  }

  @override
  String unitPriceLine(num quantity, String price) {
    return '$quantity × $price';
  }

  @override
  String get copySuffix => '(Copy)';

  @override
  String get scanFailed => 'Couldn\'t add that item. Try again.';

  @override
  String get shiftOpen => 'Shift Open';

  @override
  String salesCompletedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sales completed',
      one: '1 sale completed',
      zero: 'No sales completed',
    );
    return '$_temp0';
  }

  @override
  String avgBasket(String amount) {
    return 'Avg basket $amount';
  }

  @override
  String get openRegister => 'Open Register';

  @override
  String vsYesterday(String delta) {
    return '$delta% vs yesterday';
  }

  @override
  String activeDaysCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active days',
      one: '1 active day',
    );
    return '$_temp0';
  }

  @override
  String get counterTools => 'Counter tools';

  @override
  String get posRegisterTitle => 'POS Register';

  @override
  String get posRegisterSubtitle => 'Scan & ring up';

  @override
  String get addProductSubtitle => 'New SKU & stock';

  @override
  String categoriesAislesCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active aisles',
      one: '1 active aisle',
    );
    return '$_temp0';
  }

  @override
  String backupSavedAt(String time) {
    return 'Saved $time';
  }

  @override
  String get backupNever => 'Not backed up yet';

  @override
  String get recentSales => 'Recent sales';

  @override
  String get viewAll => 'View all';

  @override
  String get posReadyToScan => 'Ready to scan';

  @override
  String get addScan => 'Add scan';

  @override
  String get inventory => 'Inventory';

  @override
  String get allShort => 'All';

  @override
  String get searchNameOrBarcode => 'Search name or barcode...';

  @override
  String inStockCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count in stock',
      one: '1 in stock',
    );
    return '$_temp0';
  }

  @override
  String get initialStock => 'Initial stock';

  @override
  String get notesOptional => 'Notes (optional)';

  @override
  String get notesHint => 'Supplier, shelf aisle, or pack size...';

  @override
  String get saveProduct => 'Save Product';

  @override
  String get ledger => 'Ledger';

  @override
  String get searchSaleOrItem => 'Search sale # or item...';

  @override
  String get saleStatusCompleted => 'Completed';

  @override
  String get saleStatusRefunded => 'Refunded';

  @override
  String get saleStatusCancelled => 'Cancelled';

  @override
  String salesTodayCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sales today',
      one: '1 sale today',
    );
    return '$_temp0';
  }

  @override
  String vsSevenDayAvg(String delta) {
    return '$delta% vs 7-day avg';
  }

  @override
  String get weeklyRevenue => 'Weekly revenue';

  @override
  String get monthlyRevenue => 'Monthly revenue';

  @override
  String peakDay(String day) {
    return 'Peak day: $day';
  }

  @override
  String aislesCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aisles',
      one: '1 aisle',
    );
    return '$_temp0';
  }

  @override
  String productsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products',
      one: '1 product',
    );
    return '$_temp0';
  }

  @override
  String get newCategory => 'New Category';

  @override
  String get preferences => 'Preferences';

  @override
  String get securityAndBackup => 'Security & backup';

  @override
  String get pinLockSubtitle => 'Require 4-digit PIN on launch';

  @override
  String lastSavedTodayAt(String time) {
    return 'Last saved today at $time';
  }

  @override
  String lastSavedOnAt(String date) {
    return 'Last saved $date';
  }

  @override
  String get totalAmountDue => 'Total amount due';

  @override
  String get cashReceived => 'Cash received';

  @override
  String get changeToReturn => 'Change to Return';

  @override
  String get paymentSuccessful => 'Payment successful';

  @override
  String get newSale => 'New Sale';
}
