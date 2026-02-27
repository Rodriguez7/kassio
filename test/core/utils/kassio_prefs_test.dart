import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:kay_pos/core/utils/kassio_prefs.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('onboardingShown defaults to false', () async {
    expect(await KassioPrefs.isOnboardingShown(), false);
  });

  test('setOnboardingShown makes isOnboardingShown return true', () async {
    await KassioPrefs.setOnboardingShown();
    expect(await KassioPrefs.isOnboardingShown(), true);
  });

  test('shopSetupDone defaults to false', () async {
    expect(await KassioPrefs.isShopSetupDone(), false);
  });

  test('setShopSetupDone makes isShopSetupDone return true', () async {
    await KassioPrefs.setShopSetupDone();
    expect(await KassioPrefs.isShopSetupDone(), true);
  });
}
