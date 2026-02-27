import 'package:drift/native.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kay_pos/core/database/app_database.dart';
import 'package:kay_pos/features/auth/data/local_auth_data_source.dart';
import 'package:kay_pos/features/auth/providers/auth_providers.dart';
import 'package:kay_pos/features/receipt/providers/receipt_template_provider.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    final authSource = LocalAuthDataSource(db);
    await authSource.createShop(
        shopId: 'shop1', name: 'My Shop', ownerId: 'u1', currency: 'USD');
    final userId = await authSource.createOwner(
      name: 'Owner', email: 'o@o.com', pin: '1234', shopId: 'shop1',
    );
    final user = await authSource.getUserById(userId);

    container = ProviderContainer(overrides: [
      databaseProvider.overrideWithValue(db),
      sessionProvider.overrideWith((ref) => SessionState(user: user)),
    ]);
  });

  tearDown(() {
    container.dispose();
    db.close();
  });

  test('receiptTemplateProvider loads defaults when no config saved', () async {
    final template = await container.read(receiptTemplateProvider.future);
    expect(template, isNotNull);
    expect(template!.shopName, 'My Shop');
    expect(template.showCashierName, isTrue);
  });
}
