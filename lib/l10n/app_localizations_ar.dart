// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'Tajer';

  @override
  String get splashTagline => 'امسح. بع. تابع.';

  @override
  String get dashboard => 'لوحة التحكم';

  @override
  String get quickActions => 'إجراءات سريعة';

  @override
  String get pos => 'نقطة البيع';

  @override
  String get products => 'المنتجات';

  @override
  String get sales => 'المبيعات';

  @override
  String get statistics => 'الإحصائيات';

  @override
  String get allTimeSales => 'إجمالي العمليات';

  @override
  String saleCountLabel(int count) {
    return '$count مبيعات';
  }

  @override
  String get dailyRevenue => 'الإيرادات اليومية';

  @override
  String get lastSevenDays => 'آخر 7 أيام';

  @override
  String get averageSale => 'متوسط البيع';

  @override
  String get salesToday => 'مبيعات اليوم';

  @override
  String get refreshData => 'تحديث البيانات';

  @override
  String get settings => 'الإعدادات';

  @override
  String get search => 'بحث';

  @override
  String get searchProducts => 'ابحث عن المنتجات...';

  @override
  String get searchSales => 'ابحث عن المبيعات...';

  @override
  String get add => 'إضافة';

  @override
  String get edit => 'تعديل';

  @override
  String get delete => 'حذف';

  @override
  String get save => 'حفظ';

  @override
  String get cancel => 'إلغاء';

  @override
  String get confirm => 'تأكيد';

  @override
  String get clear => 'مسح';

  @override
  String get close => 'إغلاق';

  @override
  String get yes => 'نعم';

  @override
  String get no => 'لا';

  @override
  String get ok => 'حسناً';

  @override
  String get loading => 'جاري التحميل...';

  @override
  String get noData => 'لا توجد بيانات';

  @override
  String get error => 'خطأ';

  @override
  String get success => 'نجاح';

  @override
  String get product => 'منتج';

  @override
  String get productsTitle => 'المنتجات';

  @override
  String get addProduct => 'إضافة منتج';

  @override
  String get editProduct => 'تعديل المنتج';

  @override
  String get deleteProduct => 'حذف المنتج';

  @override
  String get productName => 'اسم المنتج';

  @override
  String get productNameHint => 'أدخل اسم المنتج';

  @override
  String get barcode => 'الباركود';

  @override
  String get barcodeHint => 'أدخل أو امسح الباركود';

  @override
  String get scanBarcode => 'مسح الباركود';

  @override
  String get price => 'السعر';

  @override
  String get priceHint => 'أدخل السعر';

  @override
  String get category => 'الفئة';

  @override
  String get selectCategory => 'اختر الفئة';

  @override
  String get description => 'الوصف';

  @override
  String get descriptionHint => 'أدخل الوصف (اختياري)';

  @override
  String get stock => 'المخزون';

  @override
  String get stockHint => 'أدخل كمية المخزون (اختياري)';

  @override
  String get image => 'صورة';

  @override
  String get selectImage => 'اختر صورة';

  @override
  String get removeImage => 'إزالة الصورة';

  @override
  String get favorites => 'المفضلة';

  @override
  String get allProducts => 'جميع المنتجات';

  @override
  String get noProducts => 'لا توجد منتجات';

  @override
  String get addFirstProduct => 'أضف منتجك الأول';

  @override
  String get duplicateProduct => 'نسخ المنتج';

  @override
  String get quickPriceUpdate => 'تحديث سريع للسعر';

  @override
  String get categoryTitle => 'الفئات';

  @override
  String get addCategory => 'إضافة فئة';

  @override
  String get editCategory => 'تعديل الفئة';

  @override
  String get deleteCategory => 'حذف الفئة';

  @override
  String get categoryName => 'اسم الفئة';

  @override
  String get noCategory => 'بدون فئة';

  @override
  String get noCategories => 'لا توجد فئات';

  @override
  String get uncategorized => 'غير مصنف';

  @override
  String get cart => 'السلة';

  @override
  String get carts => 'السلات';

  @override
  String cartItems(int count) {
    return '$count عناصر';
  }

  @override
  String get cartTotal => 'المجموع';

  @override
  String get newCart => 'سلة جديدة';

  @override
  String get switchCart => 'تبديل السلة';

  @override
  String get renameCart => 'إعادة تسمية السلة';

  @override
  String get closeCart => 'إغلاق السلة';

  @override
  String get clearCart => 'إفراغ السلة';

  @override
  String get cartName => 'اسم السلة';

  @override
  String get cartNameHint => 'مثال: عميل 1، طاولة 2';

  @override
  String get emptyCart => 'السلة فارغة';

  @override
  String get addProductsToCart => 'امسح أو ابحث عن منتجات لإضافتها';

  @override
  String get quantity => 'الكمية';

  @override
  String get unitPrice => 'سعر الوحدة';

  @override
  String get subtotal => 'المجموع الفرعي';

  @override
  String get increaseQuantity => 'زيادة';

  @override
  String get decreaseQuantity => 'تقليل';

  @override
  String get removeItem => 'إزالة العنصر';

  @override
  String get manualPrice => 'سعر يدوي';

  @override
  String get addManualItem => 'إضافة عنصر يدوي';

  @override
  String get itemName => 'اسم العنصر';

  @override
  String get itemNameHint => 'مثال: بيض، خبز';

  @override
  String get amount => 'المبلغ';

  @override
  String get amountHint => 'أدخل المبلغ';

  @override
  String get other => 'أخرى';

  @override
  String get otherAmount => 'مبلغ آخر';

  @override
  String get otherAmountTitle => 'إضافة مبالغ أخرى';

  @override
  String get otherAmountDescription =>
      'أدخل كل مبلغ على حدة. ستبقى المبالغ مجمعة في السلة.';

  @override
  String otherAmountsCount(int count) {
    return '$count مبالغ';
  }

  @override
  String get addAmount => 'إضافة المبلغ';

  @override
  String get doneAdding => 'تمت الإضافة';

  @override
  String get enteredAmounts => 'المبالغ المدخلة';

  @override
  String get pay => 'دفع';

  @override
  String get payment => 'الدفع';

  @override
  String get paymentTitle => 'الدفع';

  @override
  String get totalAmount => 'المبلغ الإجمالي';

  @override
  String get received => 'المستلم';

  @override
  String get receivedHint => 'أدخل المبلغ المستلم';

  @override
  String get change => 'الباقي';

  @override
  String get confirmPayment => 'تأكيد الدفع';

  @override
  String get cancelPayment => 'إلغاء الدفع';

  @override
  String get paymentSuccess => 'تم الدفع بنجاح';

  @override
  String get insufficientAmount => 'مبلغ غير كافٍ';

  @override
  String get exactAmount => 'المبلغ بالضبط';

  @override
  String get quickAdd => 'إضافة سريعة';

  @override
  String get sale => 'مبيعات';

  @override
  String get salesTitle => 'سجل المبيعات';

  @override
  String get saleDetails => 'تفاصيل البيع';

  @override
  String get saleDate => 'التاريخ';

  @override
  String get saleTime => 'الوقت';

  @override
  String get saleItems => 'العناصر';

  @override
  String get saleTotal => 'المجموع';

  @override
  String get noSales => 'لا توجد مبيعات';

  @override
  String get firstSale => 'ستظهر مبيعاتك الأولى هنا';

  @override
  String saleNumber(int number) {
    return 'بيع #$number';
  }

  @override
  String get today => 'اليوم';

  @override
  String get yesterday => 'أمس';

  @override
  String get thisWeek => 'هذا الأسبوع';

  @override
  String get thisMonth => 'هذا الشهر';

  @override
  String get revenue => 'الإيرادات';

  @override
  String get todayRevenue => 'إيرادات اليوم';

  @override
  String get weekRevenue => 'الإيرادات الأسبوعية';

  @override
  String get monthRevenue => 'الإيرادات الشهرية';

  @override
  String get salesCount => 'عدد المبيعات';

  @override
  String get topProducts => 'أفضل المنتجات';

  @override
  String get noStatistics => 'لا توجد إحصائيات';

  @override
  String get noSalesData => 'لا توجد بيانات مبيعات';

  @override
  String soldCount(int count) {
    return 'تم بيع $count';
  }

  @override
  String get import => 'استيراد';

  @override
  String get export => 'تصدير';

  @override
  String get importProducts => 'استيراد منتجات';

  @override
  String get exportProducts => 'تصدير المنتجات';

  @override
  String get fullBackup => 'نسخ احتياطي كامل';

  @override
  String get restoreBackup => 'استعادة النسخ الاحتياطي';

  @override
  String get importSuccess => 'تم الاستيراد بنجاح';

  @override
  String get exportSuccess => 'تم التصدير بنجاح';

  @override
  String get restoreSuccess => 'تمت الاستعادة بنجاح';

  @override
  String get importError => 'فشل الاستيراد';

  @override
  String get exportError => 'فشل التصدير';

  @override
  String get restoreError => 'فشل الاستعادة';

  @override
  String get mergeData => 'دمج مع الموجود';

  @override
  String get replaceData => 'استبدال جميع البيانات';

  @override
  String get share => 'مشاركة';

  @override
  String get backup => 'النسخ الاحتياطي';

  @override
  String get backupTitle => 'النسخ الاحتياطي والاستعادة';

  @override
  String get createBackup => 'إنشاء نسخة احتياطية';

  @override
  String get autoBackup => 'نسخ احتياطي تلقائي';

  @override
  String get lastBackup => 'آخر نسخة احتياطية';

  @override
  String get noBackups => 'لا توجد نسخ احتياطية';

  @override
  String get restore => 'استعادة';

  @override
  String get deleteBackup => 'حذف النسخة الاحتياطية';

  @override
  String get backupSuccess => 'تم إنشاء النسخة الاحتياطية';

  @override
  String get deleteBackupConfirm => 'حذف هذه النسخة الاحتياطية؟';

  @override
  String get restoreWarning =>
      'سيؤدي هذا إلى استبدال جميع بياناتك الحالية. هل تريد المتابعة؟';

  @override
  String get importReplaceWarning => 'استبدال جميع المنتجات الحالية؟';

  @override
  String get pickFile => 'اختر ملفًا';

  @override
  String get invalidFile => 'ملف غير صالح أو غير قابل للقراءة';

  @override
  String importedCount(int count) {
    return 'تم استيراد $count منتجًا';
  }

  @override
  String get language => 'اللغة';

  @override
  String get english => 'الإنجليزية';

  @override
  String get french => 'الفرنسية';

  @override
  String get arabic => 'العربية';

  @override
  String get theme => 'المظهر';

  @override
  String get lightTheme => 'فاتح';

  @override
  String get darkTheme => 'داكن';

  @override
  String get systemTheme => 'النظام';

  @override
  String get currency => 'العملة';

  @override
  String get currencySymbol => 'رمز العملة';

  @override
  String get shopInfo => 'معلومات المتجر';

  @override
  String get shopAndReceipt => 'المتجر والإيصال';

  @override
  String get shopInfoSubtitle => 'هوية المتجر وتفاصيل الإيصال';

  @override
  String get businessDetails => 'بيانات المتجر';

  @override
  String get receiptMessage => 'رسالة الإيصال';

  @override
  String get receiptPreview => 'معاينة الإيصال';

  @override
  String get saveChanges => 'حفظ التغييرات';

  @override
  String get shopInformationSaved => 'تم حفظ معلومات المتجر';

  @override
  String get shopName => 'اسم المتجر';

  @override
  String get shopNameHint => 'مثال: متجر الصغير';

  @override
  String get shopAddress => 'العنوان';

  @override
  String get shopAddressHint => 'الشارع، المدينة...';

  @override
  String get shopPhone => 'الهاتف';

  @override
  String get shopPhoneHint => 'مثال: 0555 12 34 56';

  @override
  String get receiptFooter => 'تذييل الإيصال';

  @override
  String get receiptFooterHint => 'رسالة شكر تظهر على الإيصالات';

  @override
  String get receipt => 'إيصال';

  @override
  String get shareReceipt => 'مشاركة الإيصال';

  @override
  String get receiptSaved => 'تم حفظ الإيصال';

  @override
  String get done => 'تم';

  @override
  String get scanner => 'الماسح';

  @override
  String get scannerSettings => 'إعدادات الماسح';

  @override
  String get soundFeedback => 'تعليق صوتي';

  @override
  String get vibrationFeedback => 'الاهتزاز';

  @override
  String get continuousScan => 'مسح متواصل';

  @override
  String get flashlight => 'مصباح_flash';

  @override
  String get cameraPermissionDenied => 'تم رفض إذن الكاميرا';

  @override
  String get unknownBarcode => 'باركود غير معروف';

  @override
  String get security => 'الأمان';

  @override
  String get pinLock => 'قفل PIN';

  @override
  String get setPin => 'تعيين PIN';

  @override
  String get changePin => 'تغيير PIN';

  @override
  String get enterPin => 'أدخل PIN';

  @override
  String get confirmPin => 'تأكيد PIN';

  @override
  String get pinMismatch => 'PINs غير متطابقة';

  @override
  String get wrongPin => 'PIN خاطئ';

  @override
  String get pinSet => 'تم تعيين PIN بنجاح';

  @override
  String get pinRemoved => 'تمت إزالة PIN';

  @override
  String get deleteConfirm => 'هل أنت متأكد؟';

  @override
  String get deleteProductConfirm => 'حذف هذا المنتج؟';

  @override
  String get deleteCategoryConfirm => 'حذف هذه الفئة؟';

  @override
  String get clearCartConfirm => 'إفراغ جميع العناصر من السلة؟';

  @override
  String get unsavedChanges => 'لديك تغييرات غير محفوظة';

  @override
  String get discardChanges => 'تجاهل التغييرات؟';

  @override
  String get productAdded => 'تمت إضافة المنتج للسلة';

  @override
  String get productRemoved => 'تمت إزالة المنتج';

  @override
  String get cartCleared => 'تم إفراغ السلة';

  @override
  String get categoryCreated => 'تم إنشاء الفئة';

  @override
  String get categoryUpdated => 'تم تحديث الفئة';

  @override
  String get categoryDeleted => 'تم حذف الفئة';

  @override
  String get productCreated => 'تم إنشاء المنتج';

  @override
  String get productUpdated => 'تم تحديث المنتج';

  @override
  String get productDeleted => 'تم حذف المنتج';

  @override
  String get requiredField => 'هذا الحقل مطلوب';

  @override
  String get invalidPrice => 'سعر غير صالح';

  @override
  String get invalidNumber => 'رقم غير صالح';

  @override
  String minValue(num value) {
    return 'الحد الأدنى للقيمة هو $value';
  }

  @override
  String noResults(String query) {
    return 'لا توجد نتائج لـ \"$query\"';
  }

  @override
  String get saveFailed => 'تعذّر الحفظ. حاول مرة أخرى.';

  @override
  String get deleteFailed => 'تعذّر الحذف. حاول مرة أخرى.';

  @override
  String get favoritesOnly => 'المفضلة فقط';

  @override
  String itemsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنصر',
      many: '$count عنصرًا',
      few: '$count عناصر',
      two: 'عنصران',
      one: 'عنصر واحد',
      zero: 'لا عناصر',
    );
    return '$_temp0';
  }

  @override
  String unitPriceLine(num quantity, String price) {
    return '$quantity × $price';
  }

  @override
  String get copySuffix => '(نسخة)';

  @override
  String get scanFailed => 'تعذّرت إضافة العنصر. حاول مرة أخرى.';

  @override
  String get shiftOpen => 'الوردية مفتوحة';

  @override
  String salesCompletedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عملية بيع مكتملة',
      many: '$count عملية بيع مكتملة',
      few: '$count عمليات بيع مكتملة',
      two: '$count عمليتا بيع مكتملتان',
      one: 'عملية بيع واحدة مكتملة',
      zero: 'لا مبيعات مكتملة',
    );
    return '$_temp0';
  }

  @override
  String avgBasket(String amount) {
    return 'متوسط السلة $amount';
  }

  @override
  String get openRegister => 'فتح الصندوق';

  @override
  String vsYesterday(String delta) {
    return '$delta% مقارنة بالأمس';
  }

  @override
  String activeDaysCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم نشط',
      many: '$count يوما نشطا',
      few: '$count أيام نشطة',
      two: 'يومان نشطان',
      one: 'يوم نشط واحد',
    );
    return '$_temp0';
  }

  @override
  String get counterTools => 'أدوات البيع';

  @override
  String get posRegisterTitle => 'نقطة البيع';

  @override
  String get posRegisterSubtitle => 'مسح وتسجيل';

  @override
  String get addProductSubtitle => 'منتج جديد ومخزون';

  @override
  String categoriesAislesCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ممر نشط',
      many: '$count ممرا نشطا',
      few: '$count ممرات نشطة',
      two: 'ممران نشطان',
      one: 'ممر نشط واحد',
    );
    return '$_temp0';
  }

  @override
  String backupSavedAt(String time) {
    return 'تم الحفظ $time';
  }

  @override
  String get backupNever => 'لا توجد نسخة احتياطية بعد';

  @override
  String get recentSales => 'آخر المبيعات';

  @override
  String get viewAll => 'عرض الكل';

  @override
  String get posReadyToScan => 'جاهز للمسح';

  @override
  String get addScan => 'إضافة المسح';

  @override
  String get inventory => 'المخزون';

  @override
  String get allShort => 'الكل';

  @override
  String get searchNameOrBarcode => 'ابحث بالاسم أو الرمز الشريطي...';

  @override
  String inStockCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count في المخزون',
      one: 'واحد في المخزون',
    );
    return '$_temp0';
  }

  @override
  String get initialStock => 'المخزون الابتدائي';

  @override
  String get notesOptional => 'ملاحظات (اختياري)';

  @override
  String get notesHint => 'المورّد، الممر، أو حجم العبوة...';

  @override
  String get saveProduct => 'حفظ المنتج';

  @override
  String get ledger => 'السجل';

  @override
  String get searchSaleOrItem => 'ابحث برقم العملية أو المنتج...';

  @override
  String get saleStatusCompleted => 'مكتملة';

  @override
  String get saleStatusRefunded => 'مُستردة';

  @override
  String get saleStatusCancelled => 'ملغاة';

  @override
  String salesTodayCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عملية بيع اليوم',
      many: '$count عملية بيع اليوم',
      few: '$count عمليات بيع اليوم',
      two: '$count عمليتا بيع اليوم',
      one: 'عملية بيع واحدة اليوم',
    );
    return '$_temp0';
  }

  @override
  String vsSevenDayAvg(String delta) {
    return '$delta% مقارنة بمتوسط 7 أيام';
  }

  @override
  String get weeklyRevenue => 'الإيرادات الأسبوعية';

  @override
  String get monthlyRevenue => 'الإيرادات الشهرية';

  @override
  String peakDay(String day) {
    return 'أفضل يوم: $day';
  }

  @override
  String aislesCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ممر',
      few: '$count ممرات',
      two: '$count ممران',
      one: 'ممر واحد',
    );
    return '$_temp0';
  }

  @override
  String productsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count منتج',
      few: '$count منتجات',
      two: '$count منتجان',
      one: 'منتج واحد',
    );
    return '$_temp0';
  }

  @override
  String get newCategory => 'فئة جديدة';

  @override
  String get preferences => 'التفضيلات';

  @override
  String get securityAndBackup => 'الأمان والنسخ الاحتياطي';

  @override
  String get pinLockSubtitle => 'طلب الرقم السري من 4 أرقام عند التشغيل';

  @override
  String lastSavedTodayAt(String time) {
    return 'تم الحفظ اليوم في $time';
  }

  @override
  String lastSavedOnAt(String date) {
    return 'تم الحفظ $date';
  }

  @override
  String get totalAmountDue => 'المبلغ المستحق';

  @override
  String get cashReceived => 'المبلغ المستلم';

  @override
  String get changeToReturn => 'الباقي للإعادة';

  @override
  String get paymentSuccessful => 'تم الدفع بنجاح';

  @override
  String get newSale => 'عملية بيع جديدة';
}
