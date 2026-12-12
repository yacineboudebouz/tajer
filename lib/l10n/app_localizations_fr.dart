// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Tajer';

  @override
  String get splashTagline => 'Scannez. Vendez. Suivez.';

  @override
  String get dashboard => 'Tableau de bord';

  @override
  String get quickActions => 'Actions rapides';

  @override
  String get pos => 'Caisse';

  @override
  String get products => 'Produits';

  @override
  String get sales => 'Ventes';

  @override
  String get statistics => 'Statistiques';

  @override
  String get allTimeSales => 'Transactions totales';

  @override
  String saleCountLabel(int count) {
    return '$count ventes';
  }

  @override
  String get dailyRevenue => 'Chiffre d’affaires quotidien';

  @override
  String get lastSevenDays => '7 derniers jours';

  @override
  String get averageSale => 'Panier moyen';

  @override
  String get salesToday => 'Ventes du jour';

  @override
  String get refreshData => 'Actualiser les données';

  @override
  String get settings => 'Paramètres';

  @override
  String get search => 'Rechercher';

  @override
  String get searchProducts => 'Rechercher des produits...';

  @override
  String get searchSales => 'Rechercher des ventes...';

  @override
  String get add => 'Ajouter';

  @override
  String get edit => 'Modifier';

  @override
  String get delete => 'Supprimer';

  @override
  String get save => 'Enregistrer';

  @override
  String get cancel => 'Annuler';

  @override
  String get confirm => 'Confirmer';

  @override
  String get clear => 'Effacer';

  @override
  String get close => 'Fermer';

  @override
  String get yes => 'Oui';

  @override
  String get no => 'Non';

  @override
  String get ok => 'OK';

  @override
  String get loading => 'Chargement...';

  @override
  String get noData => 'Aucune donnée';

  @override
  String get error => 'Erreur';

  @override
  String get success => 'Succès';

  @override
  String get product => 'Produit';

  @override
  String get productsTitle => 'Produits';

  @override
  String get addProduct => 'Ajouter un produit';

  @override
  String get editProduct => 'Modifier le produit';

  @override
  String get deleteProduct => 'Supprimer le produit';

  @override
  String get productName => 'Nom du produit';

  @override
  String get productNameHint => 'Entrez le nom du produit';

  @override
  String get barcode => 'Code-barres';

  @override
  String get barcodeHint => 'Entrez ou scannez le code-barres';

  @override
  String get scanBarcode => 'Scanner le code-barres';

  @override
  String get price => 'Prix';

  @override
  String get priceHint => 'Entrez le prix';

  @override
  String get category => 'Catégorie';

  @override
  String get selectCategory => 'Sélectionner une catégorie';

  @override
  String get description => 'Description';

  @override
  String get descriptionHint => 'Entrez une description (optionnel)';

  @override
  String get stock => 'Stock';

  @override
  String get stockHint => 'Entrez la quantité en stock (optionnel)';

  @override
  String get image => 'Image';

  @override
  String get selectImage => 'Sélectionner une image';

  @override
  String get removeImage => 'Supprimer l\'image';

  @override
  String get favorites => 'Favoris';

  @override
  String get allProducts => 'Tous les produits';

  @override
  String get noProducts => 'Aucun produit';

  @override
  String get addFirstProduct => 'Ajoutez votre premier produit';

  @override
  String get duplicateProduct => 'Dupliquer le produit';

  @override
  String get quickPriceUpdate => 'Mise à jour rapide du prix';

  @override
  String get categoryTitle => 'Catégories';

  @override
  String get addCategory => 'Ajouter une catégorie';

  @override
  String get editCategory => 'Modifier la catégorie';

  @override
  String get deleteCategory => 'Supprimer la catégorie';

  @override
  String get categoryName => 'Nom de la catégorie';

  @override
  String get noCategory => 'Sans catégorie';

  @override
  String get noCategories => 'Aucune catégorie';

  @override
  String get uncategorized => 'Non catégorisé';

  @override
  String get cart => 'Panier';

  @override
  String get carts => 'Paniers';

  @override
  String cartItems(int count) {
    return '$count articles';
  }

  @override
  String get cartTotal => 'Total';

  @override
  String get newCart => 'Nouveau panier';

  @override
  String get switchCart => 'Changer de panier';

  @override
  String get renameCart => 'Renommer le panier';

  @override
  String get closeCart => 'Fermer le panier';

  @override
  String get clearCart => 'Vider le panier';

  @override
  String get cartName => 'Nom du panier';

  @override
  String get cartNameHint => 'ex: Client 1, Table 2';

  @override
  String get emptyCart => 'Le panier est vide';

  @override
  String get addProductsToCart => 'Scannez ou recherchez des produits';

  @override
  String get quantity => 'Quantité';

  @override
  String get unitPrice => 'Prix unitaire';

  @override
  String get subtotal => 'Sous-total';

  @override
  String get increaseQuantity => 'Augmenter';

  @override
  String get decreaseQuantity => 'Diminuer';

  @override
  String get removeItem => 'Supprimer l\'article';

  @override
  String get manualPrice => 'Prix manuel';

  @override
  String get addManualItem => 'Ajouter un article';

  @override
  String get itemName => 'Nom de l\'article';

  @override
  String get itemNameHint => 'ex: Œufs, Pain';

  @override
  String get amount => 'Montant';

  @override
  String get amountHint => 'Entrez le montant';

  @override
  String get other => 'Autre';

  @override
  String get otherAmount => 'Autre montant';

  @override
  String get otherAmountTitle => 'Ajouter d’autres montants';

  @override
  String get otherAmountDescription =>
      'Saisissez chaque montant séparément. Ils restent regroupés dans le panier.';

  @override
  String otherAmountsCount(int count) {
    return '$count montants';
  }

  @override
  String get addAmount => 'Ajouter le montant';

  @override
  String get doneAdding => 'Terminer';

  @override
  String get enteredAmounts => 'Montants saisis';

  @override
  String get pay => 'Payer';

  @override
  String get payment => 'Paiement';

  @override
  String get paymentTitle => 'Paiement';

  @override
  String get totalAmount => 'Montant total';

  @override
  String get received => 'Reçu';

  @override
  String get receivedHint => 'Entrez le montant reçu';

  @override
  String get change => 'Rendu';

  @override
  String get confirmPayment => 'Confirmer le paiement';

  @override
  String get cancelPayment => 'Annuler le paiement';

  @override
  String get paymentSuccess => 'Paiement réussi';

  @override
  String get insufficientAmount => 'Montant insuffisant';

  @override
  String get exactAmount => 'Exact';

  @override
  String get quickAdd => 'Ajout rapide';

  @override
  String get sale => 'Vente';

  @override
  String get salesTitle => 'Historique des ventes';

  @override
  String get saleDetails => 'Détails de la vente';

  @override
  String get saleDate => 'Date';

  @override
  String get saleTime => 'Heure';

  @override
  String get saleItems => 'Articles';

  @override
  String get saleTotal => 'Total';

  @override
  String get noSales => 'Aucune vente';

  @override
  String get firstSale => 'Votre première vente apparaîtra ici';

  @override
  String saleNumber(int number) {
    return 'Vente #$number';
  }

  @override
  String get today => 'Aujourd\'hui';

  @override
  String get yesterday => 'Hier';

  @override
  String get thisWeek => 'Cette semaine';

  @override
  String get thisMonth => 'Ce mois';

  @override
  String get revenue => 'Revenu';

  @override
  String get todayRevenue => 'Revenu du jour';

  @override
  String get weekRevenue => 'Revenu hebdomadaire';

  @override
  String get monthRevenue => 'Revenu mensuel';

  @override
  String get salesCount => 'Nombre de ventes';

  @override
  String get topProducts => 'Produits populaires';

  @override
  String get noStatistics => 'Aucune statistique disponible';

  @override
  String get noSalesData => 'Aucune donnée de vente';

  @override
  String soldCount(int count) {
    return '$count vendu(s)';
  }

  @override
  String get import => 'Importer';

  @override
  String get export => 'Exporter';

  @override
  String get importProducts => 'Importer des produits';

  @override
  String get exportProducts => 'Exporter des produits';

  @override
  String get fullBackup => 'Sauvegarde complète';

  @override
  String get restoreBackup => 'Restaurer la sauvegarde';

  @override
  String get importSuccess => 'Import réussi';

  @override
  String get exportSuccess => 'Export réussi';

  @override
  String get restoreSuccess => 'Restauration réussie';

  @override
  String get importError => 'Échec de l\'import';

  @override
  String get exportError => 'Échec de l\'export';

  @override
  String get restoreError => 'Échec de la restauration';

  @override
  String get mergeData => 'Fusionner avec existant';

  @override
  String get replaceData => 'Remplacer toutes les données';

  @override
  String get share => 'Partager';

  @override
  String get backup => 'Sauvegarde';

  @override
  String get backupTitle => 'Sauvegarde et restauration';

  @override
  String get createBackup => 'Créer une sauvegarde';

  @override
  String get autoBackup => 'Sauvegarde automatique';

  @override
  String get lastBackup => 'Dernière sauvegarde';

  @override
  String get noBackups => 'Aucune sauvegarde';

  @override
  String get restore => 'Restaurer';

  @override
  String get deleteBackup => 'Supprimer la sauvegarde';

  @override
  String get backupSuccess => 'Sauvegarde créée';

  @override
  String get deleteBackupConfirm => 'Supprimer cette sauvegarde?';

  @override
  String get restoreWarning =>
      'Cela remplacera TOUTES les données actuelles. Continuer?';

  @override
  String get importReplaceWarning => 'Remplacer tous les produits existants?';

  @override
  String get pickFile => 'Choisir un fichier';

  @override
  String get invalidFile => 'Fichier invalide ou illisible';

  @override
  String importedCount(int count) {
    return '$count produits importés';
  }

  @override
  String get language => 'Langue';

  @override
  String get english => 'Anglais';

  @override
  String get french => 'Français';

  @override
  String get arabic => 'Arabe';

  @override
  String get theme => 'Thème';

  @override
  String get lightTheme => 'Clair';

  @override
  String get darkTheme => 'Sombre';

  @override
  String get systemTheme => 'Système';

  @override
  String get currency => 'Devise';

  @override
  String get currencySymbol => 'Symbole de la devise';

  @override
  String get shopInfo => 'Informations sur le magasin';

  @override
  String get shopAndReceipt => 'Magasin et reçu';

  @override
  String get shopInfoSubtitle => 'Identité du magasin et détails du reçu';

  @override
  String get businessDetails => 'Informations commerciales';

  @override
  String get receiptMessage => 'Message du reçu';

  @override
  String get receiptPreview => 'Aperçu du reçu';

  @override
  String get saveChanges => 'Enregistrer les modifications';

  @override
  String get shopInformationSaved => 'Informations du magasin enregistrées';

  @override
  String get shopName => 'Nom du magasin';

  @override
  String get shopNameHint => 'ex. Mon Mini Marché';

  @override
  String get shopAddress => 'Adresse';

  @override
  String get shopAddressHint => 'Rue, ville...';

  @override
  String get shopPhone => 'Téléphone';

  @override
  String get shopPhoneHint => 'ex. 0555 12 34 56';

  @override
  String get receiptFooter => 'Pied de page du reçu';

  @override
  String get receiptFooterHint => 'Message de remerciement sur les reçus';

  @override
  String get receipt => 'Reçu';

  @override
  String get shareReceipt => 'Partager le reçu';

  @override
  String get receiptSaved => 'Reçu enregistré';

  @override
  String get done => 'Terminé';

  @override
  String get scanner => 'Scanner';

  @override
  String get scannerSettings => 'Paramètres du scanner';

  @override
  String get soundFeedback => 'Retour sonore';

  @override
  String get vibrationFeedback => 'Vibration';

  @override
  String get continuousScan => 'Scan continu';

  @override
  String get flashlight => 'Lampe torche';

  @override
  String get cameraPermissionDenied => 'Permission caméra refusée';

  @override
  String get unknownBarcode => 'Code-barres inconnu';

  @override
  String get security => 'Sécurité';

  @override
  String get pinLock => 'Verrouillage PIN';

  @override
  String get setPin => 'Définir le PIN';

  @override
  String get changePin => 'Changer le PIN';

  @override
  String get enterPin => 'Entrez le PIN';

  @override
  String get confirmPin => 'Confirmez le PIN';

  @override
  String get pinMismatch => 'Les PIN ne correspondent pas';

  @override
  String get wrongPin => 'PIN incorrect';

  @override
  String get pinSet => 'PIN défini avec succès';

  @override
  String get pinRemoved => 'PIN supprimé';

  @override
  String get deleteConfirm => 'Êtes-vous sûr?';

  @override
  String get deleteProductConfirm => 'Supprimer ce produit?';

  @override
  String get deleteCategoryConfirm => 'Supprimer cette catégorie?';

  @override
  String get clearCartConfirm => 'Vider tous les articles du panier?';

  @override
  String get unsavedChanges => 'Vous avez des modifications non enregistrées';

  @override
  String get discardChanges => 'Annuler les modifications?';

  @override
  String get productAdded => 'Produit ajouté au panier';

  @override
  String get productRemoved => 'Produit supprimé';

  @override
  String get cartCleared => 'Panier vidé';

  @override
  String get categoryCreated => 'Catégorie créée';

  @override
  String get categoryUpdated => 'Catégorie mise à jour';

  @override
  String get categoryDeleted => 'Catégorie supprimée';

  @override
  String get productCreated => 'Produit créé';

  @override
  String get productUpdated => 'Produit mis à jour';

  @override
  String get productDeleted => 'Produit supprimé';

  @override
  String get requiredField => 'Ce champ est obligatoire';

  @override
  String get invalidPrice => 'Prix invalide';

  @override
  String get invalidNumber => 'Numéro invalide';

  @override
  String minValue(num value) {
    return 'La valeur minimum est $value';
  }

  @override
  String noResults(String query) {
    return 'Aucun résultat pour \"$query\"';
  }

  @override
  String get saveFailed => 'Échec de l\'enregistrement. Réessayez.';

  @override
  String get deleteFailed => 'Échec de la suppression. Réessayez.';

  @override
  String get favoritesOnly => 'Favoris uniquement';

  @override
  String itemsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articles',
      one: '1 article',
      zero: 'Aucun article',
    );
    return '$_temp0';
  }

  @override
  String unitPriceLine(num quantity, String price) {
    return '$quantity × $price';
  }

  @override
  String get copySuffix => '(copie)';

  @override
  String get scanFailed => 'Impossible d\'ajouter cet article. Réessayez.';

  @override
  String get shiftOpen => 'Service ouvert';

  @override
  String salesCompletedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ventes effectuées',
      one: '1 vente effectuée',
      zero: 'Aucune vente',
    );
    return '$_temp0';
  }

  @override
  String avgBasket(String amount) {
    return 'Panier moyen $amount';
  }

  @override
  String get openRegister => 'Ouvrir la caisse';

  @override
  String vsYesterday(String delta) {
    return '$delta% vs hier';
  }

  @override
  String activeDaysCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours actifs',
      one: '1 jour actif',
    );
    return '$_temp0';
  }

  @override
  String get counterTools => 'Outils de comptoir';

  @override
  String get posRegisterTitle => 'Caisse';

  @override
  String get posRegisterSubtitle => 'Scanner et encaisser';

  @override
  String get addProductSubtitle => 'Nouvel article et stock';

  @override
  String categoriesAislesCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count allées actives',
      one: '1 allée active',
    );
    return '$_temp0';
  }

  @override
  String backupSavedAt(String time) {
    return 'Enregistré à $time';
  }

  @override
  String get backupNever => 'Aucune sauvegarde';

  @override
  String get recentSales => 'Ventes récentes';

  @override
  String get viewAll => 'Tout voir';

  @override
  String get posReadyToScan => 'Prêt à scanner';

  @override
  String get addScan => 'Ajouter le scan';

  @override
  String get inventory => 'Inventaire';

  @override
  String get allShort => 'Tout';

  @override
  String get searchNameOrBarcode => 'Rechercher par nom ou code-barres...';

  @override
  String inStockCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count en stock',
      one: '1 en stock',
    );
    return '$_temp0';
  }

  @override
  String get initialStock => 'Stock initial';

  @override
  String get notesOptional => 'Notes (facultatif)';

  @override
  String get notesHint => 'Fournisseur, allée ou conditionnement...';

  @override
  String get saveProduct => 'Enregistrer le produit';

  @override
  String get ledger => 'Registre';

  @override
  String get searchSaleOrItem => 'Rechercher un n° de vente ou un article...';

  @override
  String get saleStatusCompleted => 'Terminée';

  @override
  String get saleStatusRefunded => 'Remboursée';

  @override
  String get saleStatusCancelled => 'Annulée';

  @override
  String salesTodayCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ventes aujourd\'hui',
      one: '1 vente aujourd\'hui',
    );
    return '$_temp0';
  }

  @override
  String vsSevenDayAvg(String delta) {
    return '$delta% vs moy. 7 jours';
  }

  @override
  String get weeklyRevenue => 'Revenu hebdomadaire';

  @override
  String get monthlyRevenue => 'Revenu mensuel';

  @override
  String peakDay(String day) {
    return 'Meilleur jour : $day';
  }

  @override
  String aislesCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count allées',
      one: '1 allée',
    );
    return '$_temp0';
  }

  @override
  String productsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count produits',
      one: '1 produit',
    );
    return '$_temp0';
  }

  @override
  String get newCategory => 'Nouvelle catégorie';

  @override
  String get preferences => 'Préférences';

  @override
  String get securityAndBackup => 'Sécurité et sauvegarde';

  @override
  String get pinLockSubtitle => 'Exiger un code PIN à 4 chiffres au lancement';

  @override
  String lastSavedTodayAt(String time) {
    return 'Enregistré aujourd\'hui à $time';
  }

  @override
  String lastSavedOnAt(String date) {
    return 'Enregistré le $date';
  }

  @override
  String get totalAmountDue => 'Montant dû';

  @override
  String get cashReceived => 'Espèces reçues';

  @override
  String get changeToReturn => 'Monnaie à rendre';

  @override
  String get paymentSuccessful => 'Paiement réussi';

  @override
  String get newSale => 'Nouvelle vente';
}
