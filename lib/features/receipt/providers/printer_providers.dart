import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../services/printer_service.dart';

export '../services/printer_service.dart' show BluetoothInfo;

// ── State ────────────────────────────────────────────────────────────────────

sealed class PrinterState {
  const PrinterState();
}

class PrinterDisconnected extends PrinterState {
  const PrinterDisconnected();
}

class PrinterConnecting extends PrinterState {
  final String macAddress;
  const PrinterConnecting(this.macAddress);
}

class PrinterConnected extends PrinterState {
  final BluetoothInfo device;
  const PrinterConnected(this.device);
}

class PrinterError extends PrinterState {
  final String message;
  const PrinterError(this.message);
}

// ── Notifier ─────────────────────────────────────────────────────────────────

class PrinterNotifier extends StateNotifier<PrinterState> {
  final FlutterSecureStorage _storage;
  static const _lastDeviceKey = 'last_printer_mac';

  PrinterNotifier(this._storage) : super(const PrinterDisconnected());

  Future<List<BluetoothInfo>> getPairedDevices() =>
      PrinterService.pairedDevices();

  Future<void> connect(BluetoothInfo device) async {
    state = PrinterConnecting(device.macAdress);
    try {
      final ok = await PrinterService.connect(device.macAdress);
      if (ok) {
        await _storage.write(key: _lastDeviceKey, value: device.macAdress);
        state = PrinterConnected(device);
      } else {
        state = const PrinterError('Connexion échouée');
      }
    } catch (e) {
      state = PrinterError(e.toString());
    }
  }

  Future<void> disconnect() async {
    await PrinterService.disconnect();
    state = const PrinterDisconnected();
  }

  Future<void> tryAutoConnect(List<BluetoothInfo> devices) async {
    final lastMac = await _storage.read(key: _lastDeviceKey);
    if (lastMac == null) return;
    final device = devices.where((d) => d.macAdress == lastMac).firstOrNull;
    if (device != null) await connect(device);
  }
}

// ── Provider ─────────────────────────────────────────────────────────────────

final printerProvider =
    StateNotifierProvider<PrinterNotifier, PrinterState>((ref) {
  return PrinterNotifier(const FlutterSecureStorage());
});
