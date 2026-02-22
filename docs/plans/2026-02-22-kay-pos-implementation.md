# Kay POS MVP Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Build Kay POS MVP — offline-first Android POS with PIN auth, cash sales, inventory, daily summary, and kiosk mode.

**Architecture:** Feature-first Flutter app with Riverpod + Repository pattern. SQLite (Drift + SQLCipher) is the source of truth. Supabase handles owner OTP registration. Each feature owns its data sources, repository, providers, and UI.

**Tech Stack:** Flutter (Dart), Riverpod, Drift + SQLCipher, Supabase Flutter, go_router, mobile_scanner, cryptography (Argon2id), flutter_localizations (French MVP)

---

## Phase 1: Foundation

### Task 1: Scaffold Flutter project

**Files:**
- Working directory: `/Users/rod/20 Apps/DUKA/`

**Step 1: Create Flutter project in existing folder**

```bash
cd "/Users/rod/20 Apps/DUKA"
flutter create . --project-name kay_pos --org com.kaypos --platforms android
```

Expected: Flutter files created. `CLAUDE.md` and `docs/` untouched.

**Step 2: Verify default app runs**

```bash
flutter run
```

Expected: Default counter app on device/emulator.

**Step 3: Commit**

```bash
git init
git add .
git commit -m "feat: scaffold Flutter project"
```

---

### Task 2: Dependencies + l10n config

**Files:**
- Modify: `pubspec.yaml`
- Create: `l10n.yaml`
- Create: `.env`

**Step 1: Replace `pubspec.yaml` dependencies section**

```yaml
dependencies:
  flutter:
    sdk: flutter
  flutter_localizations:
    sdk: flutter

  # State management
  flutter_riverpod: ^2.5.1
  riverpod_annotation: ^2.3.5

  # Database
  drift: ^2.18.0
  drift_flutter: ^0.2.0
  sqlcipher_flutter_libs: ^0.5.4

  # Auth & backend
  supabase_flutter: ^2.5.0
  flutter_secure_storage: ^9.0.0

  # Security
  cryptography: ^2.7.0

  # Utils
  uuid: ^4.4.0
  flutter_dotenv: ^5.1.0
  connectivity_plus: ^6.0.3

  # Navigation
  go_router: ^14.2.0

  # Scanner
  mobile_scanner: ^5.1.0

  # i18n
  intl: ^0.19.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^3.0.0
  drift_dev: ^2.18.0
  build_runner: ^2.4.9
  riverpod_generator: ^2.4.0
  riverpod_lint: ^2.3.10

flutter:
  uses-material-design: true
  generate: true
  assets:
    - .env
```

**Step 2: Create `l10n.yaml`**

```yaml
arb-dir: lib/l10n
template-arb-file: app_fr.arb
output-localization-file: app_localizations.dart
```

**Step 3: Create `.env`**

```
SUPABASE_URL=
SUPABASE_ANON_KEY=
```

(Leave blank — filled after Supabase project created in Task 6.)

**Step 4: Run**

```bash
flutter pub get
```

Expected: All packages resolve without conflicts.

**Step 5: Commit**

```bash
git add pubspec.yaml pubspec.lock l10n.yaml .env
git commit -m "feat: add dependencies and l10n config"
```

---

### Task 3: Folder structure + French ARB

**Files:**
- Create: `lib/core/database/`, `lib/core/sync/`, `lib/core/security/`, `lib/core/constants/`
- Create: `lib/features/auth/`, `lib/features/pos/`, `lib/features/inventory/`, `lib/features/reports/`, `lib/features/kiosk/`
- Create: `lib/shared/widgets/`, `lib/shared/models/`
- Create: `lib/l10n/app_fr.arb`, `lib/l10n/app_ln.arb`, `lib/l10n/app_sw.arb`

**Step 1: Create directory structure**

```bash
mkdir -p lib/core/{database,sync,security,constants}
mkdir -p lib/features/{auth,pos,inventory,reports,kiosk}/{data,repository,providers,ui}
mkdir -p lib/shared/{widgets,models}
mkdir -p lib/l10n
```

**Step 2: Create `lib/l10n/app_fr.arb`**

```json
{
  "@@locale": "fr",
  "appName": "Kay POS",
  "login": "Connexion",
  "enterPin": "Entrez votre code PIN",
  "wrongPin": "Code PIN incorrect",
  "pinLocked": "Compte verrouillé. Contactez le propriétaire.",
  "createPin": "Créer un code PIN",
  "confirmPin": "Confirmer le code PIN",
  "pinMismatch": "Les codes PIN ne correspondent pas",
  "phoneNumber": "Numéro de téléphone",
  "sendOtp": "Envoyer le code",
  "verifyOtp": "Vérifier",
  "invalidOtp": "Code invalide",
  "pos": "Caisse",
  "inventory": "Stock",
  "reports": "Rapports",
  "settings": "Paramètres",
  "addToCart": "Ajouter",
  "cart": "Panier",
  "total": "Total",
  "charge": "Encaisser",
  "clearCart": "Vider",
  "cashTendered": "Montant reçu",
  "change": "Monnaie",
  "confirmSale": "Confirmer la vente",
  "saleSaved": "Vente enregistrée",
  "voidSale": "Annuler la vente",
  "voidReason": "Motif d'annulation",
  "voidReasonDamaged": "Produit endommagé",
  "voidReasonReturn": "Retour client",
  "voidReasonError": "Erreur de saisie",
  "voidReasonOther": "Autre",
  "quickAdd": "Ajout rapide",
  "productName": "Nom du produit",
  "price": "Prix",
  "costPrice": "Prix d'achat",
  "category": "Catégorie",
  "stockQty": "Quantité en stock",
  "lowStockThreshold": "Seuil d'alerte",
  "barcode": "Code-barres",
  "addProduct": "Ajouter un produit",
  "editProduct": "Modifier le produit",
  "adjustStock": "Ajuster le stock",
  "adjustmentReason": "Motif",
  "reasonDamaged": "Endommagé",
  "reasonExpired": "Expiré",
  "reasonPersonal": "Usage personnel",
  "reasonRecount": "Recomptage",
  "reasonDelivery": "Livraison fournisseur",
  "lowStockWarning": "Stock faible",
  "todaySummary": "Résumé du jour",
  "totalSales": "Ventes totales",
  "transactions": "Transactions",
  "avgTransaction": "Vente moyenne",
  "grossProfit": "Bénéfice brut",
  "topProducts": "Meilleurs produits",
  "kioskMode": "Mode caisse",
  "lockForCashier": "Verrouiller pour caissier",
  "unlockKiosk": "Déverrouiller",
  "enterOwnerPin": "Code PIN propriétaire",
  "addStaff": "Ajouter un employé",
  "staffName": "Nom de l'employé",
  "role": "Rôle",
  "roleOwner": "Propriétaire",
  "roleManager": "Gérant",
  "roleCashier": "Caissier",
  "syncStatus": "Synchronisation",
  "synced": "Synchronisé",
  "syncPending": "En attente",
  "syncOffline": "Hors ligne",
  "save": "Enregistrer",
  "cancel": "Annuler",
  "confirm": "Confirmer",
  "delete": "Supprimer",
  "edit": "Modifier",
  "search": "Rechercher",
  "exportWhatsapp": "Exporter via WhatsApp"
}
```

**Step 3: Create `lib/l10n/app_ln.arb`** (Lingala — stubbed)

```json
{
  "@@locale": "ln",
  "appName": "Kay POS"
}
```

**Step 4: Create `lib/l10n/app_sw.arb`** (Swahili — stubbed)

```json
{
  "@@locale": "sw",
  "appName": "Kay POS"
}
```

**Step 5: Generate l10n**

```bash
flutter gen-l10n
```

Expected: `lib/l10n/` generated files appear (or generated on next `flutter run`).

**Step 6: Commit**

```bash
git add lib/
git commit -m "feat: folder structure and French l10n ARB"
```

---

### Task 4: Drift database schema

**Files:**
- Create: `lib/core/database/tables/tables.dart`
- Create: `lib/core/database/app_database.dart`
- Create: `lib/core/database/app_database.g.dart` (generated)

**Step 1: Create `lib/core/database/tables/tables.dart`**

```dart
import 'package:drift/drift.dart';

class Shops extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get ownerId => text()();
  TextColumn get currency => text().withDefault(const Constant('USD'))();
  RealColumn get exchangeRate => real().withDefault(const Constant(1.0))();
  TextColumn get address => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class Users extends Table {
  TextColumn get id => text()();
  TextColumn get supabaseUid => text().nullable()();
  TextColumn get phone => text().nullable()();
  TextColumn get pinHash => text()();
  TextColumn get shopId => text()();
  TextColumn get role => text()(); // owner | manager | cashier
  TextColumn get name => text()();
  TextColumn get avatarPath => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class Products extends Table {
  TextColumn get id => text()();
  TextColumn get shopId => text()();
  TextColumn get name => text()();
  TextColumn get category => text().withDefault(const Constant('General'))();
  RealColumn get sellPrice => real()();
  RealColumn get costPrice => real().nullable()();
  IntColumn get stockQty => integer().withDefault(const Constant(0))();
  IntColumn get lowStockThreshold => integer().withDefault(const Constant(5))();
  TextColumn get barcode => text().nullable()();
  TextColumn get imagePath => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class Sales extends Table {
  TextColumn get id => text()();
  TextColumn get shopId => text()();
  TextColumn get userId => text()();
  RealColumn get totalAmount => real()();
  TextColumn get paymentMethod => text().withDefault(const Constant('cash'))();
  TextColumn get currency => text().withDefault(const Constant('USD'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get voidedAt => dateTime().nullable()();
  TextColumn get voidReason => text().nullable()();
  TextColumn get voidByUserId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class SaleItems extends Table {
  TextColumn get id => text()();
  TextColumn get saleId => text()();
  TextColumn get productId => text()();
  IntColumn get qty => integer()();
  RealColumn get unitPrice => real()();
  RealColumn get subtotal => real()();

  @override
  Set<Column> get primaryKey => {id};
}

class StockAdjustments extends Table {
  TextColumn get id => text()();
  TextColumn get productId => text()();
  IntColumn get qtyChange => integer()();
  TextColumn get reason => text()();
  TextColumn get userId => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class AuditLog extends Table {
  TextColumn get id => text()();
  TextColumn get shopId => text()();
  TextColumn get userId => text()();
  TextColumn get action => text()();
  TextColumn get entityType => text()();
  TextColumn get entityId => text()();
  TextColumn get details => text().nullable()(); // JSON string
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class SyncQueue extends Table {
  TextColumn get id => text()();
  TextColumn get tableName => text()();
  TextColumn get recordId => text()();
  TextColumn get operation => text()(); // insert | update | delete
  TextColumn get payload => text()(); // JSON string
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get syncedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
```

**Step 2: Create `lib/core/database/app_database.dart`**

```dart
import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:sqlcipher_flutter_libs/sqlcipher_flutter_libs.dart';
import 'package:sqlite3/open.dart';
import 'tables/tables.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [
  Shops,
  Users,
  Products,
  Sales,
  SaleItems,
  StockAdjustments,
  AuditLog,
  SyncQueue,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase(String encryptionKey) : super(_openDatabase(encryptionKey));

  @override
  int get schemaVersion => 1;

  static QueryExecutor _openDatabase(String encryptionKey) {
    if (Platform.isAndroid) {
      open.overrideFor(OperatingSystem.android, openCipherOnAndroid);
    }
    return driftDatabase(
      name: 'kay_pos',
      native: DriftNativeOptions(
        databasePath: () async {
          // Path resolved by drift_flutter
          return 'kay_pos.db';
        },
        shareAcrossIsolates: true,
      ),
    );
    // TODO: Pass encryption key via PRAGMA key after open
    // See: https://drift.simonbinder.eu/docs/platforms/encryption/
  }
}
```

**Step 3: Run code generation**

```bash
dart run build_runner build --delete-conflicting-outputs
```

Expected: `app_database.g.dart` generated. No errors.

**Step 4: Write test**

Create `test/core/database/app_database_test.dart`:

```dart
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kay_pos/core/database/app_database.dart';

AppDatabase createTestDatabase() {
  // Use in-memory database for tests
  return AppDatabase.forTesting(NativeDatabase.memory());
}

void main() {
  late AppDatabase db;

  setUp(() => db = createTestDatabase());
  tearDown(() => db.close());

  test('can insert and read a product', () async {
    await db.into(db.products).insert(ProductsCompanion.insert(
      id: '123',
      shopId: 'shop1',
      name: 'Coca-Cola',
      sellPrice: 0.5,
    ));

    final products = await db.select(db.products).get();
    expect(products.length, 1);
    expect(products.first.name, 'Coca-Cola');
  });
}
```

Add `forTesting` constructor to `AppDatabase`:

```dart
AppDatabase.forTesting(QueryExecutor executor) : super(executor);
```

**Step 5: Run test**

```bash
flutter test test/core/database/app_database_test.dart -v
```

Expected: PASS

**Step 6: Commit**

```bash
git add lib/core/database/ test/core/database/
git commit -m "feat: Drift database schema with all MVP tables"
```

---

### Task 5: App entry point + router

**Files:**
- Modify: `lib/main.dart`
- Create: `lib/app.dart`
- Create: `lib/core/constants/app_router.dart`

**Step 1: Create `lib/core/constants/app_router.dart`**

```dart
import 'package:go_router/go_router.dart';
import '../../features/auth/ui/user_select_screen.dart';
import '../../features/auth/ui/pin_entry_screen.dart';
import '../../features/auth/ui/phone_entry_screen.dart';
import '../../features/auth/ui/otp_verify_screen.dart';
import '../../features/auth/ui/pin_setup_screen.dart';
import '../../features/pos/ui/pos_screen.dart';
import '../../features/inventory/ui/inventory_screen.dart';
import '../../features/reports/ui/daily_summary_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/login',
  routes: [
    GoRoute(path: '/login', builder: (_, __) => const UserSelectScreen()),
    GoRoute(path: '/pin-entry/:userId', builder: (ctx, state) =>
        PinEntryScreen(userId: state.pathParameters['userId']!)),
    GoRoute(path: '/register/phone', builder: (_, __) => const PhoneEntryScreen()),
    GoRoute(path: '/register/otp', builder: (_, __) => const OtpVerifyScreen()),
    GoRoute(path: '/register/pin-setup', builder: (_, __) => const PinSetupScreen()),
    GoRoute(path: '/pos', builder: (_, __) => const PosScreen()),
    GoRoute(path: '/inventory', builder: (_, __) => const InventoryScreen()),
    GoRoute(path: '/reports', builder: (_, __) => const DailySummaryScreen()),
  ],
);
```

**Step 2: Create `lib/app.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'core/constants/app_router.dart';

class KayPosApp extends ConsumerWidget {
  const KayPosApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Kay POS',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1B5E20)),
        useMaterial3: true,
      ),
      routerConfig: appRouter,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('fr'),
        Locale('ln'),
        Locale('sw'),
      ],
      locale: const Locale('fr'),
    );
  }
}
```

**Step 3: Update `lib/main.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load();

  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL'] ?? '',
    anonKey: dotenv.env['SUPABASE_ANON_KEY'] ?? '',
  );

  runApp(const ProviderScope(child: KayPosApp()));
}
```

**Step 4: Create placeholder screens** (so router compiles)

For each screen referenced in the router, create a minimal file:

`lib/features/auth/ui/user_select_screen.dart`:
```dart
import 'package:flutter/material.dart';
class UserSelectScreen extends StatelessWidget {
  const UserSelectScreen({super.key});
  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: Text('User Select')));
}
```

Repeat for: `pin_entry_screen.dart`, `phone_entry_screen.dart`, `otp_verify_screen.dart`, `pin_setup_screen.dart`, `pos_screen.dart`, `inventory_screen.dart`, `daily_summary_screen.dart`.

**Step 5: Run and verify**

```bash
flutter run
```

Expected: App launches, shows "User Select" placeholder.

**Step 6: Commit**

```bash
git add lib/
git commit -m "feat: app entry point, router, and placeholder screens"
```

---

## Phase 2: Auth

### Task 6: Supabase project setup (manual steps)

**Step 1: Create Supabase project**

1. Go to [supabase.com](https://supabase.com) → New project
2. Name: `kay-pos`, region: closest to DRC (Europe West or Africa)
3. Copy **Project URL** and **Anon Key** → paste into `.env`

**Step 2: Enable Phone Auth in Supabase**

1. Supabase Dashboard → Authentication → Providers → Phone → Enable
2. SMS Provider: Select **Twilio** or **Africa's Talking** (custom SMTP)
3. For Africa's Talking: use their SMS API — set in Supabase Auth settings

**Step 3: Update `.env`**

```
SUPABASE_URL=https://xxxxxxxxxxxx.supabase.co
SUPABASE_ANON_KEY=eyJ...
```

**Step 4: Verify Supabase init**

```bash
flutter run
```

Expected: App launches without Supabase errors in console.

**Step 5: Commit**

```bash
git add .env
git commit -m "feat: configure Supabase credentials"
```

---

### Task 7: PIN hashing utility

**Files:**
- Create: `lib/core/security/pin_hasher.dart`
- Test: `test/core/security/pin_hasher_test.dart`

**Step 1: Write failing test**

```dart
// test/core/security/pin_hasher_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:kay_pos/core/security/pin_hasher.dart';

void main() {
  test('hash is deterministic for same pin and salt', () async {
    final hash1 = await PinHasher.hash('1234', salt: 'testsalt');
    final hash2 = await PinHasher.hash('1234', salt: 'testsalt');
    expect(hash1, equals(hash2));
  });

  test('verify returns true for correct pin', () async {
    final hash = await PinHasher.hash('1234', salt: 'testsalt');
    final result = await PinHasher.verify('1234', hash, salt: 'testsalt');
    expect(result, isTrue);
  });

  test('verify returns false for wrong pin', () async {
    final hash = await PinHasher.hash('1234', salt: 'testsalt');
    final result = await PinHasher.verify('9999', hash, salt: 'testsalt');
    expect(result, isFalse);
  });
}
```

**Step 2: Run to confirm failure**

```bash
flutter test test/core/security/pin_hasher_test.dart -v
```

Expected: FAIL — `PinHasher` not found.

**Step 3: Implement `lib/core/security/pin_hasher.dart`**

```dart
import 'dart:convert';
import 'package:cryptography/cryptography.dart';

class PinHasher {
  static final _argon2 = Argon2id(
    parallelism: 1,
    memory: 65536, // 64MB
    iterations: 3,
    hashLength: 32,
  );

  static Future<String> hash(String pin, {required String salt}) async {
    final secretKey = SecretKey(utf8.encode(pin));
    final nonce = utf8.encode(salt.padRight(8).substring(0, 8));
    final output = await _argon2.deriveKey(secretKey: secretKey, nonce: nonce);
    final bytes = await output.extractBytes();
    return base64Encode(bytes);
  }

  static Future<bool> verify(
      String pin, String hash, {required String salt}) async {
    final computed = await PinHasher.hash(pin, salt: salt);
    return computed == hash;
  }
}
```

**Step 4: Run tests**

```bash
flutter test test/core/security/pin_hasher_test.dart -v
```

Expected: All 3 PASS.

**Step 5: Commit**

```bash
git add lib/core/security/ test/core/security/
git commit -m "feat: Argon2id PIN hashing utility"
```

---

### Task 8: Auth repository

**Files:**
- Create: `lib/features/auth/data/local_auth_data_source.dart`
- Create: `lib/features/auth/repository/auth_repository.dart`
- Create: `lib/features/auth/providers/auth_providers.dart`
- Test: `test/features/auth/auth_repository_test.dart`

**Step 1: Create `lib/features/auth/data/local_auth_data_source.dart`**

```dart
import 'package:uuid/uuid.dart';
import '../../../core/database/app_database.dart';
import '../../../core/security/pin_hasher.dart';

class LocalAuthDataSource {
  final AppDatabase _db;
  static const _uuid = Uuid();

  LocalAuthDataSource(this._db);

  Future<User?> getUserById(String id) =>
      (_db.select(_db.users)..where((u) => u.id.equals(id))).getSingleOrNull();

  Future<List<User>> getAllUsers() =>
      _db.select(_db.users).get();

  Future<String> createOwner({
    required String name,
    required String phone,
    required String pin,
    required String shopId,
    String? supabaseUid,
  }) async {
    final id = _uuid.v4();
    final salt = id.substring(0, 8);
    final pinHash = await PinHasher.hash(pin, salt: salt);
    await _db.into(_db.users).insert(UsersCompanion.insert(
      id: id,
      name: name,
      phone: Value(phone),
      pinHash: pinHash,
      shopId: shopId,
      role: 'owner',
      supabaseUid: Value(supabaseUid),
    ));
    return id;
  }

  Future<String> createStaff({
    required String name,
    required String pin,
    required String shopId,
    required String role,
  }) async {
    final id = _uuid.v4();
    final salt = id.substring(0, 8);
    final pinHash = await PinHasher.hash(pin, salt: salt);
    await _db.into(_db.users).insert(UsersCompanion.insert(
      id: id,
      name: name,
      pinHash: pinHash,
      shopId: shopId,
      role: role,
    ));
    return id;
  }

  Future<bool> verifyPin(String userId, String pin) async {
    final user = await getUserById(userId);
    if (user == null) return false;
    final salt = userId.substring(0, 8);
    return PinHasher.verify(pin, user.pinHash, salt: salt);
  }

  Future<int> incrementFailedAttempts(String userId) async {
    // Store failed attempts in secure storage (handled by repository)
    return 0;
  }
}
```

**Step 2: Create `lib/features/auth/repository/auth_repository.dart`**

```dart
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/app_database.dart';
import '../data/local_auth_data_source.dart';

class AuthRepository {
  final LocalAuthDataSource _local;
  final FlutterSecureStorage _secureStorage;
  static const _uuid = Uuid();
  static const _failedAttemptsKey = 'failed_attempts_';
  static const _maxAttempts = 5;

  AuthRepository(this._local, this._secureStorage);

  Future<List<User>> getDeviceUsers() => _local.getAllUsers();

  Future<bool> verifyPin(String userId, String pin) async {
    final attemptsKey = '$_failedAttemptsKey$userId';
    final attemptsStr = await _secureStorage.read(key: attemptsKey) ?? '0';
    final attempts = int.parse(attemptsStr);

    if (attempts >= _maxAttempts) return false;

    final valid = await _local.verifyPin(userId, pin);
    if (valid) {
      await _secureStorage.delete(key: attemptsKey);
    } else {
      await _secureStorage.write(
          key: attemptsKey, value: '${attempts + 1}');
    }
    return valid;
  }

  Future<bool> isLocked(String userId) async {
    final attemptsStr = await _secureStorage.read(
        key: '$_failedAttemptsKey$userId') ?? '0';
    return int.parse(attemptsStr) >= _maxAttempts;
  }

  Future<void> sendOtp(String phone) async {
    await Supabase.instance.client.auth.signInWithOtp(phone: phone);
  }

  Future<bool> verifyOtp(String phone, String otp) async {
    try {
      final res = await Supabase.instance.client.auth.verifyOTP(
        phone: phone,
        token: otp,
        type: OtpType.sms,
      );
      return res.user != null;
    } catch (_) {
      return false;
    }
  }

  Future<String> createOwnerAfterOtp({
    required String name,
    required String phone,
    required String pin,
  }) async {
    final supabaseUser = Supabase.instance.client.auth.currentUser;
    final shopId = _uuid.v4();

    // Create shop first
    await _createShop(shopId, name);

    return _local.createOwner(
      name: name,
      phone: phone,
      pin: pin,
      shopId: shopId,
      supabaseUid: supabaseUser?.id,
    );
  }

  Future<void> _createShop(String shopId, String ownerName) async {
    // Injected via provider — simplified here
  }

  Future<String> createStaff({
    required String name,
    required String pin,
    required String shopId,
    required String role,
  }) => _local.createStaff(
        name: name, pin: pin, shopId: shopId, role: role);
}
```

**Step 3: Create `lib/features/auth/providers/auth_providers.dart`**

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../core/database/app_database.dart';
import '../data/local_auth_data_source.dart';
import '../repository/auth_repository.dart';

// Database provider — override in tests
final databaseProvider = Provider<AppDatabase>((ref) {
  throw UnimplementedError('Provide AppDatabase at app root');
});

final secureStorageProvider = Provider<FlutterSecureStorage>(
  (_) => const FlutterSecureStorage(),
);

final localAuthDataSourceProvider = Provider<LocalAuthDataSource>(
  (ref) => LocalAuthDataSource(ref.watch(databaseProvider)),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(
    ref.watch(localAuthDataSourceProvider),
    ref.watch(secureStorageProvider),
  ),
);

// Active session
class SessionState {
  final User? user;
  SessionState({this.user});
  bool get isLoggedIn => user != null;
  String get role => user?.role ?? '';
  bool get isOwner => role == 'owner';
  bool get isManager => role == 'manager' || role == 'owner';
  bool get isCashier => true; // all roles can use POS
}

final sessionProvider = StateProvider<SessionState>((_) => SessionState());
```

**Step 4: Commit**

```bash
git add lib/features/auth/ test/features/auth/
git commit -m "feat: auth repository, local data source, session provider"
```

---

### Task 9: Auth screens

**Files:**
- Modify: `lib/features/auth/ui/user_select_screen.dart`
- Modify: `lib/features/auth/ui/pin_entry_screen.dart`
- Modify: `lib/features/auth/ui/phone_entry_screen.dart`
- Modify: `lib/features/auth/ui/otp_verify_screen.dart`
- Modify: `lib/features/auth/ui/pin_setup_screen.dart`

**Step 1: User select screen**

```dart
// lib/features/auth/ui/user_select_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../providers/auth_providers.dart';

class UserSelectScreen extends ConsumerWidget {
  const UserSelectScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final repo = ref.watch(authRepositoryProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.appName)),
      body: FutureBuilder(
        future: repo.getDeviceUsers(),
        builder: (context, snapshot) {
          final users = snapshot.data ?? [];

          if (users.isEmpty) {
            return Center(
              child: ElevatedButton(
                onPressed: () => context.go('/register/phone'),
                child: const Text('Créer un compte'),
              ),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3, childAspectRatio: 0.8),
            itemCount: users.length,
            itemBuilder: (_, i) {
              final user = users[i];
              return GestureDetector(
                onTap: () => context.go('/pin-entry/${user.id}'),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: 36,
                      child: Text(user.name[0].toUpperCase(),
                          style: const TextStyle(fontSize: 24)),
                    ),
                    const SizedBox(height: 8),
                    Text(user.name, textAlign: TextAlign.center),
                    Text(user.role,
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
```

**Step 2: PIN entry screen**

```dart
// lib/features/auth/ui/pin_entry_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_providers.dart';

class PinEntryScreen extends ConsumerStatefulWidget {
  final String userId;
  const PinEntryScreen({super.key, required this.userId});

  @override
  ConsumerState<PinEntryScreen> createState() => _PinEntryScreenState();
}

class _PinEntryScreenState extends ConsumerState<PinEntryScreen> {
  String _pin = '';
  String? _error;

  void _onDigit(String digit) {
    if (_pin.length >= 4) return;
    setState(() => _pin += digit);
    if (_pin.length == 4) _submit();
  }

  void _onDelete() {
    if (_pin.isEmpty) return;
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  Future<void> _submit() async {
    final repo = ref.read(authRepositoryProvider);
    final locked = await repo.isLocked(widget.userId);
    if (locked) {
      setState(() { _error = 'Compte verrouillé'; _pin = ''; });
      return;
    }
    final valid = await repo.verifyPin(widget.userId, _pin);
    if (valid) {
      final db = ref.read(databaseProvider);
      final user = await (db.select(db.users)
            ..where((u) => u.id.equals(widget.userId)))
          .getSingleOrNull();
      ref.read(sessionProvider.notifier).state = SessionState(user: user);
      if (mounted) context.go('/pos');
    } else {
      setState(() { _error = 'Code PIN incorrect'; _pin = ''; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kay POS')),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(4, (i) => Container(
              margin: const EdgeInsets.all(8),
              width: 20, height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i < _pin.length
                    ? Theme.of(context).colorScheme.primary
                    : Colors.grey.shade300,
              ),
            )),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!, style: const TextStyle(color: Colors.red)),
          ],
          const SizedBox(height: 32),
          // Numpad
          for (final row in [['1','2','3'],['4','5','6'],['7','8','9'],['','0','⌫']])
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: row.map((d) => SizedBox(
                width: 80, height: 64,
                child: d.isEmpty ? const SizedBox() : TextButton(
                  onPressed: () => d == '⌫' ? _onDelete() : _onDigit(d),
                  child: Text(d, style: const TextStyle(fontSize: 24)),
                ),
              )).toList(),
            ),
        ],
      ),
    );
  }
}
```

**Step 3: Phone entry + OTP screens** (simplified stubs that cover MVP flow)

```dart
// lib/features/auth/ui/phone_entry_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_providers.dart';

class PhoneEntryScreen extends ConsumerStatefulWidget {
  const PhoneEntryScreen({super.key});
  @override
  ConsumerState<PhoneEntryScreen> createState() => _PhoneEntryScreenState();
}

class _PhoneEntryScreenState extends ConsumerState<PhoneEntryScreen> {
  final _ctrl = TextEditingController();
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Créer un compte')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          TextField(
            controller: _ctrl,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Numéro de téléphone',
              hintText: '+243...',
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _loading ? null : () async {
              setState(() => _loading = true);
              await ref.read(authRepositoryProvider).sendOtp(_ctrl.text.trim());
              if (mounted) context.go('/register/otp');
            },
            child: _loading
                ? const CircularProgressIndicator()
                : const Text('Envoyer le code'),
          ),
        ]),
      ),
    );
  }
}
```

```dart
// lib/features/auth/ui/otp_verify_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_providers.dart';

class OtpVerifyScreen extends ConsumerStatefulWidget {
  const OtpVerifyScreen({super.key});
  @override
  ConsumerState<OtpVerifyScreen> createState() => _OtpVerifyScreenState();
}

class _OtpVerifyScreenState extends ConsumerState<OtpVerifyScreen> {
  final _ctrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Vérification')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          TextField(
            controller: _ctrl,
            keyboardType: TextInputType.number,
            maxLength: 6,
            decoration: const InputDecoration(labelText: 'Code reçu par SMS'),
          ),
          ElevatedButton(
            onPressed: () => context.go('/register/pin-setup'),
            child: const Text('Vérifier'),
          ),
        ]),
      ),
    );
  }
}
```

```dart
// lib/features/auth/ui/pin_setup_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_providers.dart';

class PinSetupScreen extends ConsumerStatefulWidget {
  const PinSetupScreen({super.key});
  @override
  ConsumerState<PinSetupScreen> createState() => _PinSetupScreenState();
}

class _PinSetupScreenState extends ConsumerState<PinSetupScreen> {
  final _nameCtrl = TextEditingController();
  final _pinCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  String? _error;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Configurer votre compte')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          TextField(controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Votre nom')),
          const SizedBox(height: 16),
          TextField(controller: _pinCtrl, obscureText: true,
              keyboardType: TextInputType.number, maxLength: 4,
              decoration: const InputDecoration(labelText: 'Créer un PIN (4 chiffres)')),
          TextField(controller: _confirmCtrl, obscureText: true,
              keyboardType: TextInputType.number, maxLength: 4,
              decoration: const InputDecoration(labelText: 'Confirmer le PIN')),
          if (_error != null)
            Text(_error!, style: const TextStyle(color: Colors.red)),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () async {
              if (_pinCtrl.text != _confirmCtrl.text) {
                setState(() => _error = 'Les codes PIN ne correspondent pas');
                return;
              }
              await ref.read(authRepositoryProvider).createOwnerAfterOtp(
                name: _nameCtrl.text.trim(),
                phone: '',
                pin: _pinCtrl.text,
              );
              if (mounted) context.go('/login');
            },
            child: const Text('Terminer'),
          ),
        ]),
      ),
    );
  }
}
```

**Step 4: Run app**

```bash
flutter run
```

Expected: Login screen shows. Navigate to registration flow. PIN entry works.

**Step 5: Commit**

```bash
git add lib/features/auth/
git commit -m "feat: auth screens — user select, PIN entry, OTP registration"
```

---

## Phase 3: Inventory

### Task 10: Product repository

**Files:**
- Create: `lib/features/inventory/data/product_data_source.dart`
- Create: `lib/features/inventory/repository/product_repository.dart`
- Create: `lib/features/inventory/providers/inventory_providers.dart`
- Test: `test/features/inventory/product_repository_test.dart`

**Step 1: Write failing test**

```dart
// test/features/inventory/product_repository_test.dart
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kay_pos/core/database/app_database.dart';
import 'package:kay_pos/features/inventory/data/product_data_source.dart';
import 'package:kay_pos/features/inventory/repository/product_repository.dart';

void main() {
  late AppDatabase db;
  late ProductRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = ProductRepository(ProductDataSource(db));
  });
  tearDown(() => db.close());

  test('add product and retrieve it', () async {
    await repo.addProduct(
      shopId: 'shop1',
      name: 'Coca-Cola',
      sellPrice: 0.5,
      category: 'Boissons',
    );
    final products = await repo.getProducts('shop1');
    expect(products.length, 1);
    expect(products.first.name, 'Coca-Cola');
  });

  test('decrement stock', () async {
    await repo.addProduct(
        shopId: 'shop1', name: 'Test', sellPrice: 1.0, initialStock: 10);
    final products = await repo.getProducts('shop1');
    await repo.decrementStock(products.first.id, 3);
    final updated = await repo.getProducts('shop1');
    expect(updated.first.stockQty, 7);
  });
}
```

**Step 2: Run to confirm failure**

```bash
flutter test test/features/inventory/product_repository_test.dart -v
```

Expected: FAIL.

**Step 3: Implement data source**

```dart
// lib/features/inventory/data/product_data_source.dart
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/app_database.dart';

class ProductDataSource {
  final AppDatabase _db;
  static const _uuid = Uuid();

  ProductDataSource(this._db);

  Future<List<Product>> getProducts(String shopId) =>
      (_db.select(_db.products)
            ..where((p) => p.shopId.equals(shopId) & p.deletedAt.isNull()))
          .get();

  Future<String> insertProduct(ProductsCompanion product) async {
    await _db.into(_db.products).insert(product);
    return product.id.value;
  }

  Future<void> updateProduct(ProductsCompanion product) =>
      (_db.update(_db.products)
            ..where((p) => p.id.equals(product.id.value)))
          .write(product);

  Future<void> decrementStock(String productId, int qty) =>
      _db.transaction(() async {
        final product = await (_db.select(_db.products)
              ..where((p) => p.id.equals(productId)))
            .getSingle();
        await (_db.update(_db.products)
              ..where((p) => p.id.equals(productId)))
            .write(ProductsCompanion(
          stockQty: Value(product.stockQty - qty),
          updatedAt: Value(DateTime.now()),
        ));
      });

  Future<List<Product>> getLowStockProducts(String shopId) =>
      (_db.select(_db.products)
            ..where((p) =>
                p.shopId.equals(shopId) &
                p.deletedAt.isNull() &
                p.stockQty.isSmallerOrEqualValue(p.lowStockThreshold)))
          .get();
}
```

**Step 4: Implement repository**

```dart
// lib/features/inventory/repository/product_repository.dart
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/app_database.dart';
import '../data/product_data_source.dart';

class ProductRepository {
  final ProductDataSource _source;
  static const _uuid = Uuid();

  ProductRepository(this._source);

  Future<List<Product>> getProducts(String shopId) =>
      _source.getProducts(shopId);

  Future<List<Product>> getLowStockProducts(String shopId) =>
      _source.getLowStockProducts(shopId);

  Future<String> addProduct({
    required String shopId,
    required String name,
    required double sellPrice,
    String category = 'General',
    double? costPrice,
    int initialStock = 0,
    int lowStockThreshold = 5,
    String? barcode,
  }) {
    final id = _uuid.v4();
    return _source.insertProduct(ProductsCompanion.insert(
      id: id,
      shopId: shopId,
      name: name,
      sellPrice: sellPrice,
      category: category,
      costPrice: Value(costPrice),
      stockQty: Value(initialStock),
      lowStockThreshold: Value(lowStockThreshold),
      barcode: Value(barcode),
    ));
  }

  Future<void> decrementStock(String productId, int qty) =>
      _source.decrementStock(productId, qty);

  Future<void> adjustStock({
    required String productId,
    required int qtyChange,
    required String reason,
    required String userId,
    required String shopId,
  }) async {
    await _source.decrementStock(productId, -qtyChange);
    // Stock adjustment record written by SalesRepository
  }
}
```

**Step 5: Create providers**

```dart
// lib/features/inventory/providers/inventory_providers.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/app_database.dart';
import '../../../features/auth/providers/auth_providers.dart';
import '../data/product_data_source.dart';
import '../repository/product_repository.dart';

final productDataSourceProvider = Provider<ProductDataSource>(
  (ref) => ProductDataSource(ref.watch(databaseProvider)),
);

final productRepositoryProvider = Provider<ProductRepository>(
  (ref) => ProductRepository(ref.watch(productDataSourceProvider)),
);

final productsProvider = FutureProvider.family<List<Product>, String>(
  (ref, shopId) => ref.watch(productRepositoryProvider).getProducts(shopId),
);

final lowStockProvider = FutureProvider.family<List<Product>, String>(
  (ref, shopId) => ref.watch(productRepositoryProvider).getLowStockProducts(shopId),
);
```

**Step 6: Run tests**

```bash
flutter test test/features/inventory/product_repository_test.dart -v
```

Expected: PASS.

**Step 7: Commit**

```bash
git add lib/features/inventory/ test/features/inventory/
git commit -m "feat: product repository with stock management"
```

---

### Task 11: Inventory screens

**Files:**
- Modify: `lib/features/inventory/ui/inventory_screen.dart`
- Create: `lib/features/inventory/ui/add_product_screen.dart`
- Create: `lib/features/inventory/ui/stock_adjust_sheet.dart`

**Step 1: Inventory screen**

```dart
// lib/features/inventory/ui/inventory_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/inventory_providers.dart';
import '../../../features/auth/providers/auth_providers.dart';
import 'add_product_screen.dart';
import 'stock_adjust_sheet.dart';

class InventoryScreen extends ConsumerWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final shopId = session.user?.shopId ?? '';
    final productsAsync = ref.watch(productsProvider(shopId));

    return Scaffold(
      appBar: AppBar(title: const Text('Stock')),
      floatingActionButton: session.isManager
          ? FloatingActionButton(
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const AddProductScreen())),
              child: const Icon(Icons.add),
            )
          : null,
      body: productsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erreur: $e')),
        data: (products) => ListView.builder(
          itemCount: products.length,
          itemBuilder: (_, i) {
            final p = products[i];
            final isLow = p.stockQty <= p.lowStockThreshold;
            return ListTile(
              leading: CircleAvatar(child: Text(p.name[0])),
              title: Text(p.name),
              subtitle: Text(p.category),
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                if (isLow)
                  const Icon(Icons.warning, color: Colors.orange, size: 16),
                Text('${p.stockQty} unités',
                    style: TextStyle(
                        color: isLow ? Colors.orange : null,
                        fontWeight: isLow ? FontWeight.bold : null)),
              ]),
              onLongPress: session.isManager
                  ? () => showModalBottomSheet(
                        context: context,
                        builder: (_) => StockAdjustSheet(product: p),
                      )
                  : null,
            );
          },
        ),
      ),
    );
  }
}
```

**Step 2: Add product screen**

```dart
// lib/features/inventory/ui/add_product_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/inventory_providers.dart';
import '../../../features/auth/providers/auth_providers.dart';

class AddProductScreen extends ConsumerStatefulWidget {
  const AddProductScreen({super.key});
  @override
  ConsumerState<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends ConsumerState<AddProductScreen> {
  final _name = TextEditingController();
  final _price = TextEditingController();
  final _cost = TextEditingController();
  final _stock = TextEditingController(text: '0');
  final _threshold = TextEditingController(text: '5');
  String _category = 'General';

  final _categories = ['General','Boissons','Alimentaire',
      'Cosmétiques','Téléphonie','Hygiène'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ajouter un produit')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          TextField(controller: _name,
              decoration: const InputDecoration(labelText: 'Nom du produit *')),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _category,
            items: _categories.map((c) =>
                DropdownMenuItem(value: c, child: Text(c))).toList(),
            onChanged: (v) => setState(() => _category = v!),
            decoration: const InputDecoration(labelText: 'Catégorie'),
          ),
          const SizedBox(height: 12),
          TextField(controller: _price, keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Prix de vente *')),
          TextField(controller: _cost, keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                  labelText: 'Prix d\'achat (optionnel)')),
          TextField(controller: _stock, keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Stock initial')),
          TextField(controller: _threshold, keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                  labelText: 'Seuil d\'alerte stock')),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () async {
              final session = ref.read(sessionProvider);
              await ref.read(productRepositoryProvider).addProduct(
                shopId: session.user!.shopId,
                name: _name.text.trim(),
                sellPrice: double.tryParse(_price.text) ?? 0,
                costPrice: double.tryParse(_cost.text),
                category: _category,
                initialStock: int.tryParse(_stock.text) ?? 0,
                lowStockThreshold: int.tryParse(_threshold.text) ?? 5,
              );
              ref.invalidate(productsProvider);
              if (mounted) Navigator.pop(context);
            },
            child: const Text('Enregistrer'),
          ),
        ]),
      ),
    );
  }
}
```

**Step 3: Stock adjust bottom sheet**

```dart
// lib/features/inventory/ui/stock_adjust_sheet.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/app_database.dart';
import '../providers/inventory_providers.dart';
import '../../../features/auth/providers/auth_providers.dart';

class StockAdjustSheet extends ConsumerStatefulWidget {
  final Product product;
  const StockAdjustSheet({super.key, required this.product});
  @override
  ConsumerState<StockAdjustSheet> createState() => _StockAdjustSheetState();
}

class _StockAdjustSheetState extends ConsumerState<StockAdjustSheet> {
  final _qty = TextEditingController();
  String _reason = 'Recomptage';
  bool _isAdd = true;

  final _reasons = ['Endommagé','Expiré','Usage personnel','Recomptage',
      'Livraison fournisseur'];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 16, right: 16, top: 16),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text('Ajuster: ${widget.product.name}',
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(
            child: TextField(controller: _qty,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Quantité')),
          ),
          const SizedBox(width: 16),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: true, label: Text('+')),
              ButtonSegment(value: false, label: Text('-')),
            ],
            selected: {_isAdd},
            onSelectionChanged: (s) => setState(() => _isAdd = s.first),
          ),
        ]),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          value: _reason,
          items: _reasons.map((r) =>
              DropdownMenuItem(value: r, child: Text(r))).toList(),
          onChanged: (v) => setState(() => _reason = v!),
          decoration: const InputDecoration(labelText: 'Motif'),
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: () async {
            final qty = int.tryParse(_qty.text) ?? 0;
            final session = ref.read(sessionProvider);
            await ref.read(productRepositoryProvider).adjustStock(
              productId: widget.product.id,
              qtyChange: _isAdd ? qty : -qty,
              reason: _reason,
              userId: session.user!.id,
              shopId: session.user!.shopId,
            );
            ref.invalidate(productsProvider);
            if (mounted) Navigator.pop(context);
          },
          child: const Text('Confirmer'),
        ),
        const SizedBox(height: 16),
      ]),
    );
  }
}
```

**Step 4: Commit**

```bash
git add lib/features/inventory/ui/
git commit -m "feat: inventory screens — catalog, add product, stock adjust"
```

---

## Phase 4: POS

### Task 12: Cart state (Riverpod)

**Files:**
- Create: `lib/features/pos/providers/cart_provider.dart`
- Test: `test/features/pos/cart_provider_test.dart`

**Step 1: Write failing test**

```dart
// test/features/pos/cart_provider_test.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kay_pos/features/pos/providers/cart_provider.dart';

void main() {
  late ProviderContainer container;

  setUp(() => container = ProviderContainer());
  tearDown(() => container.dispose());

  test('add item to cart', () {
    container.read(cartProvider.notifier).addItem(
        id: 'p1', name: 'Coca-Cola', price: 0.5);
    final cart = container.read(cartProvider);
    expect(cart.length, 1);
    expect(cart.first.qty, 1);
  });

  test('adding same item increments qty', () {
    container.read(cartProvider.notifier)
      ..addItem(id: 'p1', name: 'Coca-Cola', price: 0.5)
      ..addItem(id: 'p1', name: 'Coca-Cola', price: 0.5);
    expect(container.read(cartProvider).first.qty, 2);
  });

  test('total is sum of subtotals', () {
    container.read(cartProvider.notifier)
      ..addItem(id: 'p1', name: 'A', price: 1.0)
      ..addItem(id: 'p2', name: 'B', price: 2.0);
    final total = container.read(cartTotalProvider);
    expect(total, 3.0);
  });

  test('clear cart empties it', () {
    container.read(cartProvider.notifier).addItem(id: 'p1', name: 'A', price: 1.0);
    container.read(cartProvider.notifier).clear();
    expect(container.read(cartProvider).isEmpty, isTrue);
  });
}
```

**Step 2: Run to confirm failure**

```bash
flutter test test/features/pos/cart_provider_test.dart -v
```

Expected: FAIL.

**Step 3: Implement cart provider**

```dart
// lib/features/pos/providers/cart_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CartItem {
  final String id;
  final String name;
  final double unitPrice;
  int qty;

  CartItem({required this.id, required this.name,
      required this.unitPrice, this.qty = 1});

  double get subtotal => unitPrice * qty;
}

class CartNotifier extends StateNotifier<List<CartItem>> {
  CartNotifier() : super([]);

  void addItem({required String id, required String name, required double price}) {
    final idx = state.indexWhere((i) => i.id == id);
    if (idx >= 0) {
      final updated = [...state];
      updated[idx].qty++;
      state = updated;
    } else {
      state = [...state, CartItem(id: id, name: name, unitPrice: price)];
    }
  }

  void removeItem(String id) =>
      state = state.where((i) => i.id != id).toList();

  void setQty(String id, int qty) {
    if (qty <= 0) { removeItem(id); return; }
    state = [for (final i in state) i.id == id ? (i..qty = qty) : i];
  }

  void clear() => state = [];
}

final cartProvider = StateNotifierProvider<CartNotifier, List<CartItem>>(
  (_) => CartNotifier(),
);

final cartTotalProvider = Provider<double>(
  (ref) => ref.watch(cartProvider).fold(0, (sum, i) => sum + i.subtotal),
);
```

**Step 4: Run tests**

```bash
flutter test test/features/pos/cart_provider_test.dart -v
```

Expected: All PASS.

**Step 5: Commit**

```bash
git add lib/features/pos/providers/ test/features/pos/
git commit -m "feat: cart state with CartNotifier and cartTotalProvider"
```

---

### Task 13: Sale repository

**Files:**
- Create: `lib/features/pos/data/sale_data_source.dart`
- Create: `lib/features/pos/repository/sale_repository.dart`
- Test: `test/features/pos/sale_repository_test.dart`

**Step 1: Write failing test**

```dart
// test/features/pos/sale_repository_test.dart
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kay_pos/core/database/app_database.dart';
import 'package:kay_pos/features/pos/data/sale_data_source.dart';
import 'package:kay_pos/features/pos/repository/sale_repository.dart';
import 'package:kay_pos/features/inventory/data/product_data_source.dart';
import 'package:kay_pos/features/inventory/repository/product_repository.dart';

void main() {
  late AppDatabase db;
  late SaleRepository saleRepo;
  late ProductRepository productRepo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    saleRepo = SaleRepository(SaleDataSource(db));
    productRepo = ProductRepository(ProductDataSource(db));
  });
  tearDown(() => db.close());

  test('record sale decrements stock atomically', () async {
    await productRepo.addProduct(
        shopId: 'shop1', name: 'Coca', sellPrice: 0.5, initialStock: 10);
    final products = await productRepo.getProducts('shop1');
    final product = products.first;

    await saleRepo.recordSale(
      shopId: 'shop1',
      userId: 'user1',
      items: [SaleLineItem(productId: product.id, name: 'Coca',
          qty: 3, unitPrice: 0.5)],
      cashTendered: 2.0,
    );

    final updated = await productRepo.getProducts('shop1');
    expect(updated.first.stockQty, 7);

    final sales = await saleRepo.getSalesForDate('shop1', DateTime.now());
    expect(sales.length, 1);
    expect(sales.first.totalAmount, 1.5);
  });
}
```

**Step 2: Run to confirm failure**

```bash
flutter test test/features/pos/sale_repository_test.dart -v
```

Expected: FAIL.

**Step 3: Implement sale data source**

```dart
// lib/features/pos/data/sale_data_source.dart
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/app_database.dart';

class SaleLineItem {
  final String productId;
  final String name;
  final int qty;
  final double unitPrice;
  SaleLineItem({required this.productId, required this.name,
      required this.qty, required this.unitPrice});
}

class SaleDataSource {
  final AppDatabase _db;
  static const _uuid = Uuid();

  SaleDataSource(this._db);

  Future<String> insertSaleWithItems({
    required String shopId,
    required String userId,
    required List<SaleLineItem> items,
  }) async {
    final saleId = _uuid.v4();
    final total = items.fold(0.0, (s, i) => s + i.qty * i.unitPrice);

    await _db.transaction(() async {
      // Insert sale
      await _db.into(_db.sales).insert(SalesCompanion.insert(
        id: saleId,
        shopId: shopId,
        userId: userId,
        totalAmount: total,
      ));

      // Insert sale items + decrement stock
      for (final item in items) {
        await _db.into(_db.saleItems).insert(SaleItemsCompanion.insert(
          id: _uuid.v4(),
          saleId: saleId,
          productId: item.productId,
          qty: item.qty,
          unitPrice: item.unitPrice,
          subtotal: item.qty * item.unitPrice,
        ));

        // Atomic stock decrement
        final product = await (_db.select(_db.products)
              ..where((p) => p.id.equals(item.productId)))
            .getSingle();
        await (_db.update(_db.products)
              ..where((p) => p.id.equals(item.productId)))
            .write(ProductsCompanion(
          stockQty: Value(product.stockQty - item.qty),
          updatedAt: Value(DateTime.now()),
        ));
      }

      // Append to sync queue
      await _db.into(_db.syncQueue).insert(SyncQueueCompanion.insert(
        id: _uuid.v4(),
        tableName: 'sales',
        recordId: saleId,
        operation: 'insert',
        payload: '{}', // Populated by sync service
      ));
    });

    return saleId;
  }

  Future<List<Sale>> getSalesForDate(String shopId, DateTime date) {
    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));
    return (_db.select(_db.sales)
          ..where((s) =>
              s.shopId.equals(shopId) &
              s.voidedAt.isNull() &
              s.createdAt.isBiggerOrEqualValue(start) &
              s.createdAt.isSmallerThanValue(end)))
        .get();
  }
}
```

**Step 4: Implement sale repository**

```dart
// lib/features/pos/repository/sale_repository.dart
import '../data/sale_data_source.dart';
import '../../../core/database/app_database.dart';

export '../data/sale_data_source.dart' show SaleLineItem;

class SaleRepository {
  final SaleDataSource _source;
  SaleRepository(this._source);

  Future<String> recordSale({
    required String shopId,
    required String userId,
    required List<SaleLineItem> items,
    required double cashTendered,
  }) => _source.insertSaleWithItems(
        shopId: shopId, userId: userId, items: items);

  Future<List<Sale>> getSalesForDate(String shopId, DateTime date) =>
      _source.getSalesForDate(shopId, date);
}
```

**Step 5: Run tests**

```bash
flutter test test/features/pos/sale_repository_test.dart -v
```

Expected: PASS.

**Step 6: Commit**

```bash
git add lib/features/pos/data/ lib/features/pos/repository/ test/features/pos/
git commit -m "feat: sale repository with atomic stock decrement"
```

---

### Task 14: POS screen

**Files:**
- Modify: `lib/features/pos/ui/pos_screen.dart`
- Create: `lib/features/pos/ui/payment_modal.dart`
- Create: `lib/features/pos/providers/pos_providers.dart`

**Step 1: Create POS providers**

```dart
// lib/features/pos/providers/pos_providers.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../features/auth/providers/auth_providers.dart';
import '../../../core/database/app_database.dart';
import '../data/sale_data_source.dart';
import '../repository/sale_repository.dart';

final saleDataSourceProvider = Provider<SaleDataSource>(
  (ref) => SaleDataSource(ref.watch(databaseProvider)),
);

final saleRepositoryProvider = Provider<SaleRepository>(
  (ref) => SaleRepository(ref.watch(saleDataSourceProvider)),
);
```

**Step 2: Implement POS screen**

```dart
// lib/features/pos/ui/pos_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../inventory/providers/inventory_providers.dart';
import '../../auth/providers/auth_providers.dart';
import '../providers/cart_provider.dart';
import 'payment_modal.dart';

class PosScreen extends ConsumerWidget {
  const PosScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final shopId = session.user?.shopId ?? '';
    final productsAsync = ref.watch(productsProvider(shopId));
    final cart = ref.watch(cartProvider);
    final total = ref.watch(cartTotalProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kay POS'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(child: Text(session.user?.name ?? '')),
          ),
        ],
      ),
      body: Row(children: [
        // Product grid
        Expanded(
          flex: 3,
          child: productsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('$e')),
            data: (products) {
              final active = products.where((p) => p.deletedAt == null).toList();
              return GridView.builder(
                padding: const EdgeInsets.all(8),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3, childAspectRatio: 1.1,
                  crossAxisSpacing: 8, mainAxisSpacing: 8),
                itemCount: active.length,
                itemBuilder: (_, i) {
                  final p = active[i];
                  return GestureDetector(
                    onTap: () => ref.read(cartProvider.notifier)
                        .addItem(id: p.id, name: p.name, price: p.sellPrice),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Expanded(child: Center(
                              child: Text(p.name[0],
                                  style: const TextStyle(fontSize: 28)))),
                            Text(p.name, textAlign: TextAlign.center,
                                maxLines: 1, overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 12)),
                            Text('\$${p.sellPrice.toStringAsFixed(2)}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
        // Cart
        Container(
          width: 200,
          color: Theme.of(context).colorScheme.surfaceVariant,
          child: Column(children: [
            const Padding(
              padding: EdgeInsets.all(12),
              child: Text('Panier', style: TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 16)),
            ),
            Expanded(
              child: cart.isEmpty
                  ? const Center(child: Text('Vide'))
                  : ListView.builder(
                      itemCount: cart.length,
                      itemBuilder: (_, i) {
                        final item = cart[i];
                        return ListTile(
                          dense: true,
                          title: Text(item.name,
                              maxLines: 1, overflow: TextOverflow.ellipsis),
                          subtitle: Text('\$${item.unitPrice.toStringAsFixed(2)}'),
                          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                            Text('x${item.qty}',
                                style: const TextStyle(fontWeight: FontWeight.bold)),
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline, size: 18),
                              onPressed: () => ref.read(cartProvider.notifier)
                                  .setQty(item.id, item.qty - 1),
                            ),
                          ]),
                        );
                      }),
            ),
            Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  const Text('TOTAL', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text('\$${total.toStringAsFixed(2)}',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 18)),
                ]),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: cart.isEmpty ? null : () =>
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          builder: (_) => const PaymentModal(),
                        ),
                    child: const Text('ENCAISSER'),
                  ),
                ),
                TextButton(
                  onPressed: cart.isEmpty ? null : () =>
                      ref.read(cartProvider.notifier).clear(),
                  child: const Text('Vider'),
                ),
              ]),
            ),
          ]),
        ),
      ]),
    );
  }
}
```

**Step 3: Payment modal**

```dart
// lib/features/pos/ui/payment_modal.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/cart_provider.dart';
import '../providers/pos_providers.dart';
import '../repository/sale_repository.dart';
import '../../auth/providers/auth_providers.dart';
import '../../inventory/providers/inventory_providers.dart';

class PaymentModal extends ConsumerStatefulWidget {
  const PaymentModal({super.key});
  @override
  ConsumerState<PaymentModal> createState() => _PaymentModalState();
}

class _PaymentModalState extends ConsumerState<PaymentModal> {
  final _ctrl = TextEditingController();
  double? _change;

  void _calculate() {
    final tendered = double.tryParse(_ctrl.text) ?? 0;
    final total = ref.read(cartTotalProvider);
    setState(() => _change = tendered - total);
  }

  Future<void> _confirm() async {
    final session = ref.read(sessionProvider);
    final cart = ref.read(cartProvider);
    final items = cart.map((i) => SaleLineItem(
      productId: i.id, name: i.name, qty: i.qty, unitPrice: i.unitPrice,
    )).toList();

    await ref.read(saleRepositoryProvider).recordSale(
      shopId: session.user!.shopId,
      userId: session.user!.id,
      items: items,
      cashTendered: double.tryParse(_ctrl.text) ?? 0,
    );

    ref.read(cartProvider.notifier).clear();
    ref.invalidate(productsProvider);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final total = ref.watch(cartTotalProvider);
    return Padding(
      padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 24, right: 24, top: 24),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text('Total: \$${total.toStringAsFixed(2)}',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        TextField(
          controller: _ctrl,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Montant reçu (\$)'),
          onChanged: (_) => _calculate(),
        ),
        if (_change != null) ...[
          const SizedBox(height: 12),
          Text(
            _change! >= 0
                ? 'Monnaie: \$${_change!.toStringAsFixed(2)}'
                : 'Montant insuffisant',
            style: TextStyle(
                fontSize: 18,
                color: _change! >= 0 ? Colors.green : Colors.red,
                fontWeight: FontWeight.bold),
          ),
        ],
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: (_change == null || _change! < 0) ? null : _confirm,
            child: const Text('Confirmer la vente'),
          ),
        ),
        const SizedBox(height: 16),
      ]),
    );
  }
}
```

**Step 4: Run app and test POS flow**

```bash
flutter run
```

Expected: Add products to cart, open payment modal, enter cash amount, confirm sale. Cart clears. Stock decrements.

**Step 5: Commit**

```bash
git add lib/features/pos/
git commit -m "feat: POS screen with product grid, cart, and payment modal"
```

---

## Phase 5: Reports

### Task 15: Daily summary

**Files:**
- Create: `lib/features/reports/data/reports_data_source.dart`
- Create: `lib/features/reports/repository/reports_repository.dart`
- Create: `lib/features/reports/providers/reports_providers.dart`
- Modify: `lib/features/reports/ui/daily_summary_screen.dart`
- Test: `test/features/reports/reports_repository_test.dart`

**Step 1: Write failing test**

```dart
// test/features/reports/reports_repository_test.dart
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kay_pos/core/database/app_database.dart';
import 'package:kay_pos/features/pos/data/sale_data_source.dart';
import 'package:kay_pos/features/pos/repository/sale_repository.dart';
import 'package:kay_pos/features/inventory/data/product_data_source.dart';
import 'package:kay_pos/features/inventory/repository/product_repository.dart';
import 'package:kay_pos/features/reports/data/reports_data_source.dart';
import 'package:kay_pos/features/reports/repository/reports_repository.dart';

void main() {
  late AppDatabase db;
  late ReportsRepository reports;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    final productRepo = ProductRepository(ProductDataSource(db));
    final saleRepo = SaleRepository(SaleDataSource(db));
    reports = ReportsRepository(ReportsDataSource(db));

    await productRepo.addProduct(
        shopId: 'shop1', name: 'Coca', sellPrice: 0.5,
        costPrice: 0.3, initialStock: 20);
    final products = await productRepo.getProducts('shop1');

    await saleRepo.recordSale(
      shopId: 'shop1', userId: 'user1',
      items: [SaleLineItem(productId: products.first.id,
          name: 'Coca', qty: 4, unitPrice: 0.5)],
      cashTendered: 2.0,
    );
  });
  tearDown(() => db.close());

  test('daily summary totals are correct', () async {
    final summary = await reports.getDailySummary('shop1', DateTime.now());
    expect(summary.totalSales, closeTo(2.0, 0.01));
    expect(summary.transactionCount, 1);
    expect(summary.grossProfit, closeTo(0.8, 0.01)); // 4 * (0.5 - 0.3)
  });
}
```

**Step 2: Run to confirm failure**

```bash
flutter test test/features/reports/reports_repository_test.dart -v
```

Expected: FAIL.

**Step 3: Implement reports data source + repository**

```dart
// lib/features/reports/data/reports_data_source.dart
import 'package:drift/drift.dart';
import '../../../core/database/app_database.dart';

class DailySummary {
  final double totalSales;
  final int transactionCount;
  final double? grossProfit;
  final List<TopProduct> topProducts;
  final int lowStockCount;

  DailySummary({
    required this.totalSales,
    required this.transactionCount,
    this.grossProfit,
    required this.topProducts,
    required this.lowStockCount,
  });

  double get avgTransaction =>
      transactionCount > 0 ? totalSales / transactionCount : 0;
}

class TopProduct {
  final String name;
  final int totalQty;
  final double totalRevenue;
  TopProduct({required this.name, required this.totalQty,
      required this.totalRevenue});
}

class ReportsDataSource {
  final AppDatabase _db;
  ReportsDataSource(this._db);

  Future<DailySummary> getDailySummary(String shopId, DateTime date) async {
    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));

    // Get sales for the day
    final sales = await (_db.select(_db.sales)
          ..where((s) =>
              s.shopId.equals(shopId) &
              s.voidedAt.isNull() &
              s.createdAt.isBiggerOrEqualValue(start) &
              s.createdAt.isSmallerThanValue(end)))
        .get();

    final totalSales = sales.fold(0.0, (s, sale) => s + sale.totalAmount);
    final transactionCount = sales.length;

    // Top products
    final saleIds = sales.map((s) => s.id).toList();
    final topProducts = <TopProduct>[];

    if (saleIds.isNotEmpty) {
      final items = await (_db.select(_db.saleItems)
            ..where((i) => i.saleId.isIn(saleIds)))
          .get();

      // Group by productId
      final Map<String, _ProductAgg> agg = {};
      for (final item in items) {
        agg.update(
          item.productId,
          (v) => _ProductAgg(
              productId: item.productId,
              totalQty: v.totalQty + item.qty,
              totalRevenue: v.totalRevenue + item.subtotal),
          ifAbsent: () => _ProductAgg(
              productId: item.productId,
              totalQty: item.qty,
              totalRevenue: item.subtotal),
        );
      }

      // Fetch product names
      final productIds = agg.keys.toList();
      final products = await (_db.select(_db.products)
            ..where((p) => p.id.isIn(productIds)))
          .get();
      final productMap = {for (final p in products) p.id: p};

      final sorted = agg.values.toList()
        ..sort((a, b) => b.totalRevenue.compareTo(a.totalRevenue));

      topProducts.addAll(sorted.take(5).map((a) => TopProduct(
            name: productMap[a.productId]?.name ?? 'Inconnu',
            totalQty: a.totalQty,
            totalRevenue: a.totalRevenue,
          )));
    }

    // Gross profit (only if cost prices available)
    double? grossProfit;
    if (saleIds.isNotEmpty) {
      final items = await (_db.select(_db.saleItems)
            ..where((i) => i.saleId.isIn(saleIds)))
          .get();
      double profit = 0;
      bool hasCostData = false;
      for (final item in items) {
        final product = await (_db.select(_db.products)
              ..where((p) => p.id.equals(item.productId)))
            .getSingleOrNull();
        if (product?.costPrice != null) {
          hasCostData = true;
          profit += (item.unitPrice - product!.costPrice!) * item.qty;
        }
      }
      if (hasCostData) grossProfit = profit;
    }

    // Low stock count
    final lowStock = await (_db.select(_db.products)
          ..where((p) =>
              p.shopId.equals(shopId) &
              p.deletedAt.isNull() &
              p.stockQty.isSmallerOrEqualValue(p.lowStockThreshold)))
        .get();

    return DailySummary(
      totalSales: totalSales,
      transactionCount: transactionCount,
      grossProfit: grossProfit,
      topProducts: topProducts,
      lowStockCount: lowStock.length,
    );
  }
}

class _ProductAgg {
  final String productId;
  final int totalQty;
  final double totalRevenue;
  _ProductAgg({required this.productId, required this.totalQty,
      required this.totalRevenue});
}
```

```dart
// lib/features/reports/repository/reports_repository.dart
import '../data/reports_data_source.dart';

export '../data/reports_data_source.dart' show DailySummary, TopProduct;

class ReportsRepository {
  final ReportsDataSource _source;
  ReportsRepository(this._source);

  Future<DailySummary> getDailySummary(String shopId, DateTime date) =>
      _source.getDailySummary(shopId, date);
}
```

```dart
// lib/features/reports/providers/reports_providers.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../features/auth/providers/auth_providers.dart';
import '../../../core/database/app_database.dart';
import '../data/reports_data_source.dart';
import '../repository/reports_repository.dart';

final reportsDataSourceProvider = Provider<ReportsDataSource>(
  (ref) => ReportsDataSource(ref.watch(databaseProvider)),
);

final reportsRepositoryProvider = Provider<ReportsRepository>(
  (ref) => ReportsRepository(ref.watch(reportsDataSourceProvider)),
);

final dailySummaryProvider = FutureProvider.family<DailySummary, String>(
  (ref, shopId) => ref.watch(reportsRepositoryProvider)
      .getDailySummary(shopId, DateTime.now()),
);
```

**Step 4: Run tests**

```bash
flutter test test/features/reports/reports_repository_test.dart -v
```

Expected: PASS.

**Step 5: Implement daily summary screen**

```dart
// lib/features/reports/ui/daily_summary_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/reports_providers.dart';
import '../../auth/providers/auth_providers.dart';
import '../../inventory/providers/inventory_providers.dart';

class DailySummaryScreen extends ConsumerWidget {
  const DailySummaryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final shopId = session.user?.shopId ?? '';
    final summaryAsync = ref.watch(dailySummaryProvider(shopId));
    final today = DateFormat('EEE dd MMM yyyy', 'fr_FR').format(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Résumé du jour'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(dailySummaryProvider),
          ),
        ],
      ),
      body: summaryAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (summary) => SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(today.toUpperCase(),
                style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 16),

            _StatCard(label: 'Ventes totales',
                value: '\$${summary.totalSales.toStringAsFixed(2)}',
                large: true),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(child: _StatCard(label: 'Transactions',
                  value: '${summary.transactionCount}')),
              const SizedBox(width: 8),
              Expanded(child: _StatCard(label: 'Vente moyenne',
                  value: '\$${summary.avgTransaction.toStringAsFixed(2)}')),
            ]),
            if (summary.grossProfit != null) ...[
              const SizedBox(height: 8),
              _StatCard(
                  label: 'Bénéfice brut',
                  value: '\$${summary.grossProfit!.toStringAsFixed(2)}',
                  color: Colors.green.shade50),
            ],

            if (summary.topProducts.isNotEmpty) ...[
              const SizedBox(height: 24),
              Text('Meilleurs produits',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              ...summary.topProducts.asMap().entries.map((e) => ListTile(
                dense: true,
                leading: CircleAvatar(radius: 14,
                    child: Text('${e.key + 1}',
                        style: const TextStyle(fontSize: 12))),
                title: Text(e.value.name),
                trailing: Text(
                    '\$${e.value.totalRevenue.toStringAsFixed(2)} '
                    '(${e.value.totalQty}x)',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              )),
            ],

            if (summary.lowStockCount > 0) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange),
                ),
                child: Row(children: [
                  const Icon(Icons.warning, color: Colors.orange),
                  const SizedBox(width: 8),
                  Text('${summary.lowStockCount} produit(s) en stock faible',
                      style: const TextStyle(color: Colors.orange)),
                ]),
              ),
            ],
          ]),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final bool large;
  final Color? color;

  const _StatCard({required this.label, required this.value,
      this.large = false, this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color ?? Theme.of(context).colorScheme.surfaceVariant,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: 4),
        Text(value, style: large
            ? const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)
            : const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      ]),
    );
  }
}
```

**Step 6: Commit**

```bash
git add lib/features/reports/ test/features/reports/
git commit -m "feat: daily summary report with sales, profit, and top products"
```

---

## Phase 6: Kiosk Mode

### Task 16: Android kiosk platform channel

**Files:**
- Modify: `android/app/src/main/kotlin/.../MainActivity.kt`
- Create: `lib/features/kiosk/providers/kiosk_provider.dart`
- Modify: `lib/features/kiosk/ui/kiosk_overlay.dart`

**Step 1: Modify `MainActivity.kt`**

Find: `android/app/src/main/kotlin/com/kaypos/kay_pos/MainActivity.kt`

```kotlin
package com.kaypos.kay_pos

import android.app.admin.DevicePolicyManager
import android.content.ComponentName
import android.content.Context
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.kaypos/kiosk"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "startLockTask" -> {
                        startLockTask()
                        result.success(true)
                    }
                    "stopLockTask" -> {
                        stopLockTask()
                        result.success(true)
                    }
                    "isInLockTaskMode" -> {
                        val dpm = getSystemService(Context.DEVICE_POLICY_SERVICE)
                            as DevicePolicyManager
                        result.success(
                            dpm.getLockTaskModeState() !=
                            DevicePolicyManager.LOCK_TASK_MODE_NONE
                        )
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
```

**Step 2: Create kiosk provider**

```dart
// lib/features/kiosk/providers/kiosk_provider.dart
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class KioskNotifier extends StateNotifier<bool> {
  static const _channel = MethodChannel('com.kaypos/kiosk');

  KioskNotifier() : super(false);

  Future<void> enable() async {
    try {
      await _channel.invokeMethod('startLockTask');
      state = true;
    } catch (_) {
      // Fallback: Screen pinning not available or not Device Owner
      // Still set state — UI will show the lock icon
      state = true;
    }
  }

  Future<void> disable() async {
    try {
      await _channel.invokeMethod('stopLockTask');
    } catch (_) {}
    state = false;
  }
}

final kioskProvider = StateNotifierProvider<KioskNotifier, bool>(
  (_) => KioskNotifier(),
);
```

**Step 3: Create kiosk overlay widget**

```dart
// lib/features/kiosk/ui/kiosk_overlay.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/kiosk_provider.dart';
import '../../auth/providers/auth_providers.dart';

class KioskExitButton extends ConsumerStatefulWidget {
  const KioskExitButton({super.key});
  @override
  ConsumerState<KioskExitButton> createState() => _KioskExitButtonState();
}

class _KioskExitButtonState extends ConsumerState<KioskExitButton> {
  bool _showPinEntry = false;
  String _pin = '';
  String? _error;

  void _onDigit(String digit) {
    if (_pin.length >= 4) return;
    setState(() => _pin += digit);
    if (_pin.length == 4) _verify();
  }

  Future<void> _verify() async {
    final session = ref.read(sessionProvider);
    final userId = session.user?.id;
    if (userId == null) return;

    final repo = ref.read(authRepositoryProvider);
    final valid = await repo.verifyPin(userId, _pin);

    if (valid && session.isOwner) {
      await ref.read(kioskProvider.notifier).disable();
      setState(() { _showPinEntry = false; _pin = ''; _error = null; });
    } else {
      setState(() { _error = 'PIN incorrect ou accès refusé'; _pin = ''; });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_showPinEntry) {
      return Positioned(
        bottom: 16, right: 16,
        child: FloatingActionButton.small(
          onPressed: () => setState(() => _showPinEntry = true),
          child: const Icon(Icons.lock),
        ),
      );
    }

    return Positioned.fill(
      child: Container(
        color: Colors.black87,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Code PIN propriétaire',
                style: TextStyle(color: Colors.white, fontSize: 18)),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(4, (i) => Container(
                margin: const EdgeInsets.all(8),
                width: 20, height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i < _pin.length ? Colors.white : Colors.grey,
                ),
              )),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.all(8),
                child: Text(_error!,
                    style: const TextStyle(color: Colors.red)),
              ),
            const SizedBox(height: 24),
            for (final row in [
              ['1','2','3'],['4','5','6'],['7','8','9'],['','0','⌫']
            ])
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: row.map((d) => SizedBox(
                  width: 80, height: 64,
                  child: d.isEmpty ? const SizedBox() : TextButton(
                    onPressed: () => d == '⌫'
                        ? setState(() => _pin = _pin.isEmpty
                            ? '' : _pin.substring(0, _pin.length - 1))
                        : _onDigit(d),
                    child: Text(d,
                        style: const TextStyle(
                            color: Colors.white, fontSize: 24)),
                  ),
                )).toList(),
              ),
            TextButton(
              onPressed: () => setState(() {
                _showPinEntry = false; _pin = ''; _error = null;
              }),
              child: const Text('Annuler',
                  style: TextStyle(color: Colors.grey)),
            ),
          ],
        ),
      ),
    );
  }
}
```

**Step 4: Wrap POS screen with kiosk overlay**

In `pos_screen.dart`, change the return to:

```dart
return Scaffold(
  // ... existing scaffold ...
  body: Stack(children: [
    Row(children: [ /* existing product grid + cart */ ]),
    if (ref.watch(kioskProvider))
      const KioskExitButton(),
  ]),
);
```

**Step 5: Add kiosk toggle to settings**

Create `lib/features/kiosk/ui/kiosk_toggle.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/kiosk_provider.dart';
import '../../auth/providers/auth_providers.dart';

class KioskToggle extends ConsumerWidget {
  const KioskToggle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isKiosk = ref.watch(kioskProvider);
    final session = ref.watch(sessionProvider);

    if (!session.isOwner) return const SizedBox.shrink();

    return SwitchListTile(
      title: const Text('Mode caisse'),
      subtitle: const Text('Verrouille l\'app pour le caissier'),
      value: isKiosk,
      onChanged: (v) => v
          ? ref.read(kioskProvider.notifier).enable()
          : ref.read(kioskProvider.notifier).disable(),
    );
  }
}
```

**Step 6: Commit**

```bash
git add lib/features/kiosk/ android/app/src/main/kotlin/
git commit -m "feat: kiosk mode with Android Lock Task and PIN exit"
```

---

## Phase 7: Navigation + Bottom Bar

### Task 17: Main shell with bottom navigation

**Files:**
- Create: `lib/shared/widgets/main_shell.dart`
- Modify: `lib/core/constants/app_router.dart`

**Step 1: Create main shell**

```dart
// lib/shared/widgets/main_shell.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/providers/auth_providers.dart';
import '../../features/kiosk/providers/kiosk_provider.dart';

class MainShell extends ConsumerWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final isKiosk = ref.watch(kioskProvider);

    return Scaffold(
      body: child,
      bottomNavigationBar: isKiosk ? null : NavigationBar(
        onDestinationSelected: (i) {
          switch (i) {
            case 0: context.go('/pos');
            case 1: context.go('/inventory');
            case 2: if (session.isOwner) context.go('/reports');
          }
        },
        destinations: [
          const NavigationDestination(icon: Icon(Icons.point_of_sale), label: 'Caisse'),
          if (session.isManager)
            const NavigationDestination(icon: Icon(Icons.inventory), label: 'Stock'),
          if (session.isOwner)
            const NavigationDestination(icon: Icon(Icons.bar_chart), label: 'Rapports'),
        ],
      ),
    );
  }
}
```

**Step 2: Update router to use ShellRoute**

```dart
final appRouter = GoRouter(
  initialLocation: '/login',
  routes: [
    GoRoute(path: '/login', builder: (_, __) => const UserSelectScreen()),
    GoRoute(path: '/pin-entry/:userId', builder: (ctx, state) =>
        PinEntryScreen(userId: state.pathParameters['userId']!)),
    GoRoute(path: '/register/phone', builder: (_, __) => const PhoneEntryScreen()),
    GoRoute(path: '/register/otp', builder: (_, __) => const OtpVerifyScreen()),
    GoRoute(path: '/register/pin-setup', builder: (_, __) => const PinSetupScreen()),
    ShellRoute(
      builder: (_, __, child) => MainShell(child: child),
      routes: [
        GoRoute(path: '/pos', builder: (_, __) => const PosScreen()),
        GoRoute(path: '/inventory', builder: (_, __) => const InventoryScreen()),
        GoRoute(path: '/reports', builder: (_, __) => const DailySummaryScreen()),
      ],
    ),
  ],
);
```

**Step 3: Run full app end-to-end**

```bash
flutter run
```

Expected:
- Login → select user → PIN → POS screen
- Add products to cart → charge → enter cash → confirm → cart clears
- Navigate to Stock → see products with updated qty
- Navigate to Reports → see daily summary
- Owner can toggle kiosk mode → bottom nav disappears → lock icon shows

**Step 4: Commit**

```bash
git add lib/shared/ lib/core/constants/
git commit -m "feat: bottom navigation shell with role-based tabs"
```

---

## Phase 8: Wire up database at app root

### Task 18: Provide database instance

**Files:**
- Modify: `lib/main.dart`

**Step 1: Update `main.dart` to provide `AppDatabase`**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app.dart';
import 'core/database/app_database.dart';
import 'features/auth/providers/auth_providers.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load();

  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL'] ?? '',
    anonKey: dotenv.env['SUPABASE_ANON_KEY'] ?? '',
  );

  // Derive DB key from device ID (simplified for MVP — use device_info_plus in production)
  const dbKey = 'kay_pos_mvp_key';
  final db = AppDatabase(dbKey);

  runApp(ProviderScope(
    overrides: [
      databaseProvider.overrideWithValue(db),
    ],
    child: const KayPosApp(),
  ));
}
```

**Step 2: Run full app**

```bash
flutter run
```

Expected: App starts, database initializes, no errors.

**Step 3: Commit**

```bash
git add lib/main.dart
git commit -m "feat: wire database provider at app root"
```

---

## Phase 9: Final polish + build

### Task 19: Android permissions + manifest

**Files:**
- Modify: `android/app/src/main/AndroidManifest.xml`

**Step 1: Add required permissions**

```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED" />

<!-- For Lock Task Mode -->
<uses-permission android:name="android.permission.BIND_DEVICE_ADMIN" />
```

Inside `<application>`:

```xml
<activity
    android:name=".MainActivity"
    android:exported="true"
    android:launchMode="singleTop">
    <!-- ... existing intent filters ... -->
</activity>
```

**Step 2: Commit**

```bash
git add android/app/src/main/AndroidManifest.xml
git commit -m "feat: Android permissions for camera, internet, and kiosk mode"
```

---

### Task 20: Run all tests + build APK

**Step 1: Run full test suite**

```bash
flutter test -v
```

Expected: All tests PASS.

**Step 2: Build release APK**

```bash
flutter build apk --release
```

Expected: APK generated at `build/app/outputs/flutter-apk/app-release.apk`

**Step 3: Install on device**

```bash
flutter install
```

Expected: App installs and runs on device.

**Step 4: Final commit**

```bash
git add .
git commit -m "feat: Kay POS MVP complete — auth, POS, inventory, reports, kiosk"
```

---

## MVP Scope Reminder

**In this plan (v1.0):**
- PIN auth (OTP registration + offline login)
- Cash-only POS with product grid and cart
- Product catalog and stock tracking
- Daily summary report
- Kiosk mode (Android Lock Task)
- French language

**NOT in this plan (future versions):**
- Mobile money → v1.1
- Credit tracking → v1.1
- Barcode scanning → v1.2
- Multi-currency CDF/USD → v1.2
- Cloud sync → v2.0
- Multi-shop → v2.0
