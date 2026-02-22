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
