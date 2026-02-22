import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_fr.dart';
import 'app_localizations_ln.dart';
import 'app_localizations_sw.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('fr'),
    Locale('ln'),
    Locale('sw'),
  ];

  /// No description provided for @appName.
  ///
  /// In fr, this message translates to:
  /// **'Kay POS'**
  String get appName;

  /// No description provided for @login.
  ///
  /// In fr, this message translates to:
  /// **'Connexion'**
  String get login;

  /// No description provided for @enterPin.
  ///
  /// In fr, this message translates to:
  /// **'Entrez votre code PIN'**
  String get enterPin;

  /// No description provided for @wrongPin.
  ///
  /// In fr, this message translates to:
  /// **'Code PIN incorrect'**
  String get wrongPin;

  /// No description provided for @pinLocked.
  ///
  /// In fr, this message translates to:
  /// **'Compte verrouillé. Contactez le propriétaire.'**
  String get pinLocked;

  /// No description provided for @createPin.
  ///
  /// In fr, this message translates to:
  /// **'Créer un code PIN'**
  String get createPin;

  /// No description provided for @confirmPin.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer le code PIN'**
  String get confirmPin;

  /// No description provided for @pinMismatch.
  ///
  /// In fr, this message translates to:
  /// **'Les codes PIN ne correspondent pas'**
  String get pinMismatch;

  /// No description provided for @phoneNumber.
  ///
  /// In fr, this message translates to:
  /// **'Numéro de téléphone'**
  String get phoneNumber;

  /// No description provided for @sendOtp.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer le code'**
  String get sendOtp;

  /// No description provided for @verifyOtp.
  ///
  /// In fr, this message translates to:
  /// **'Vérifier'**
  String get verifyOtp;

  /// No description provided for @invalidOtp.
  ///
  /// In fr, this message translates to:
  /// **'Code invalide'**
  String get invalidOtp;

  /// No description provided for @pos.
  ///
  /// In fr, this message translates to:
  /// **'Caisse'**
  String get pos;

  /// No description provided for @inventory.
  ///
  /// In fr, this message translates to:
  /// **'Stock'**
  String get inventory;

  /// No description provided for @reports.
  ///
  /// In fr, this message translates to:
  /// **'Rapports'**
  String get reports;

  /// No description provided for @settings.
  ///
  /// In fr, this message translates to:
  /// **'Paramètres'**
  String get settings;

  /// No description provided for @addToCart.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter'**
  String get addToCart;

  /// No description provided for @cart.
  ///
  /// In fr, this message translates to:
  /// **'Panier'**
  String get cart;

  /// No description provided for @total.
  ///
  /// In fr, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @charge.
  ///
  /// In fr, this message translates to:
  /// **'Encaisser'**
  String get charge;

  /// No description provided for @clearCart.
  ///
  /// In fr, this message translates to:
  /// **'Vider'**
  String get clearCart;

  /// No description provided for @cashTendered.
  ///
  /// In fr, this message translates to:
  /// **'Montant reçu'**
  String get cashTendered;

  /// No description provided for @change.
  ///
  /// In fr, this message translates to:
  /// **'Monnaie'**
  String get change;

  /// No description provided for @confirmSale.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer la vente'**
  String get confirmSale;

  /// No description provided for @saleSaved.
  ///
  /// In fr, this message translates to:
  /// **'Vente enregistrée'**
  String get saleSaved;

  /// No description provided for @voidSale.
  ///
  /// In fr, this message translates to:
  /// **'Annuler la vente'**
  String get voidSale;

  /// No description provided for @voidReason.
  ///
  /// In fr, this message translates to:
  /// **'Motif d\'annulation'**
  String get voidReason;

  /// No description provided for @voidReasonDamaged.
  ///
  /// In fr, this message translates to:
  /// **'Produit endommagé'**
  String get voidReasonDamaged;

  /// No description provided for @voidReasonReturn.
  ///
  /// In fr, this message translates to:
  /// **'Retour client'**
  String get voidReasonReturn;

  /// No description provided for @voidReasonError.
  ///
  /// In fr, this message translates to:
  /// **'Erreur de saisie'**
  String get voidReasonError;

  /// No description provided for @voidReasonOther.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get voidReasonOther;

  /// No description provided for @quickAdd.
  ///
  /// In fr, this message translates to:
  /// **'Ajout rapide'**
  String get quickAdd;

  /// No description provided for @productName.
  ///
  /// In fr, this message translates to:
  /// **'Nom du produit'**
  String get productName;

  /// No description provided for @price.
  ///
  /// In fr, this message translates to:
  /// **'Prix'**
  String get price;

  /// No description provided for @costPrice.
  ///
  /// In fr, this message translates to:
  /// **'Prix d\'achat'**
  String get costPrice;

  /// No description provided for @category.
  ///
  /// In fr, this message translates to:
  /// **'Catégorie'**
  String get category;

  /// No description provided for @stockQty.
  ///
  /// In fr, this message translates to:
  /// **'Quantité en stock'**
  String get stockQty;

  /// No description provided for @lowStockThreshold.
  ///
  /// In fr, this message translates to:
  /// **'Seuil d\'alerte'**
  String get lowStockThreshold;

  /// No description provided for @barcode.
  ///
  /// In fr, this message translates to:
  /// **'Code-barres'**
  String get barcode;

  /// No description provided for @addProduct.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un produit'**
  String get addProduct;

  /// No description provided for @editProduct.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le produit'**
  String get editProduct;

  /// No description provided for @adjustStock.
  ///
  /// In fr, this message translates to:
  /// **'Ajuster le stock'**
  String get adjustStock;

  /// No description provided for @adjustmentReason.
  ///
  /// In fr, this message translates to:
  /// **'Motif'**
  String get adjustmentReason;

  /// No description provided for @reasonDamaged.
  ///
  /// In fr, this message translates to:
  /// **'Endommagé'**
  String get reasonDamaged;

  /// No description provided for @reasonExpired.
  ///
  /// In fr, this message translates to:
  /// **'Expiré'**
  String get reasonExpired;

  /// No description provided for @reasonPersonal.
  ///
  /// In fr, this message translates to:
  /// **'Usage personnel'**
  String get reasonPersonal;

  /// No description provided for @reasonRecount.
  ///
  /// In fr, this message translates to:
  /// **'Recomptage'**
  String get reasonRecount;

  /// No description provided for @reasonDelivery.
  ///
  /// In fr, this message translates to:
  /// **'Livraison fournisseur'**
  String get reasonDelivery;

  /// No description provided for @lowStockWarning.
  ///
  /// In fr, this message translates to:
  /// **'Stock faible'**
  String get lowStockWarning;

  /// No description provided for @todaySummary.
  ///
  /// In fr, this message translates to:
  /// **'Résumé du jour'**
  String get todaySummary;

  /// No description provided for @totalSales.
  ///
  /// In fr, this message translates to:
  /// **'Ventes totales'**
  String get totalSales;

  /// No description provided for @transactions.
  ///
  /// In fr, this message translates to:
  /// **'Transactions'**
  String get transactions;

  /// No description provided for @avgTransaction.
  ///
  /// In fr, this message translates to:
  /// **'Vente moyenne'**
  String get avgTransaction;

  /// No description provided for @grossProfit.
  ///
  /// In fr, this message translates to:
  /// **'Bénéfice brut'**
  String get grossProfit;

  /// No description provided for @topProducts.
  ///
  /// In fr, this message translates to:
  /// **'Meilleurs produits'**
  String get topProducts;

  /// No description provided for @kioskMode.
  ///
  /// In fr, this message translates to:
  /// **'Mode caisse'**
  String get kioskMode;

  /// No description provided for @lockForCashier.
  ///
  /// In fr, this message translates to:
  /// **'Verrouiller pour caissier'**
  String get lockForCashier;

  /// No description provided for @unlockKiosk.
  ///
  /// In fr, this message translates to:
  /// **'Déverrouiller'**
  String get unlockKiosk;

  /// No description provided for @enterOwnerPin.
  ///
  /// In fr, this message translates to:
  /// **'Code PIN propriétaire'**
  String get enterOwnerPin;

  /// No description provided for @addStaff.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un employé'**
  String get addStaff;

  /// No description provided for @staffName.
  ///
  /// In fr, this message translates to:
  /// **'Nom de l\'employé'**
  String get staffName;

  /// No description provided for @role.
  ///
  /// In fr, this message translates to:
  /// **'Rôle'**
  String get role;

  /// No description provided for @roleOwner.
  ///
  /// In fr, this message translates to:
  /// **'Propriétaire'**
  String get roleOwner;

  /// No description provided for @roleManager.
  ///
  /// In fr, this message translates to:
  /// **'Gérant'**
  String get roleManager;

  /// No description provided for @roleCashier.
  ///
  /// In fr, this message translates to:
  /// **'Caissier'**
  String get roleCashier;

  /// No description provided for @syncStatus.
  ///
  /// In fr, this message translates to:
  /// **'Synchronisation'**
  String get syncStatus;

  /// No description provided for @synced.
  ///
  /// In fr, this message translates to:
  /// **'Synchronisé'**
  String get synced;

  /// No description provided for @syncPending.
  ///
  /// In fr, this message translates to:
  /// **'En attente'**
  String get syncPending;

  /// No description provided for @syncOffline.
  ///
  /// In fr, this message translates to:
  /// **'Hors ligne'**
  String get syncOffline;

  /// No description provided for @save.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer'**
  String get confirm;

  /// No description provided for @delete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get edit;

  /// No description provided for @search.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher'**
  String get search;

  /// No description provided for @exportWhatsapp.
  ///
  /// In fr, this message translates to:
  /// **'Exporter via WhatsApp'**
  String get exportWhatsapp;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['fr', 'ln', 'sw'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'fr':
      return AppLocalizationsFr();
    case 'ln':
      return AppLocalizationsLn();
    case 'sw':
      return AppLocalizationsSw();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
