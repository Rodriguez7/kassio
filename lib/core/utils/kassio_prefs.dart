import 'package:shared_preferences/shared_preferences.dart';

class KassioPrefs {
  static const _onboardingKey = 'onboarding_shown';
  static const _shopSetupKey  = 'shop_setup_done';

  static Future<bool> isOnboardingShown() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_onboardingKey) ?? false;
  }

  static Future<void> setOnboardingShown() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingKey, true);
  }

  static Future<bool> isShopSetupDone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_shopSetupKey) ?? false;
  }

  static Future<void> setShopSetupDone() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_shopSetupKey, true);
  }
}
