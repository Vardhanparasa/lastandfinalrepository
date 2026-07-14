import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';

/// Mirrors the BLE logic from the original HTML/JS app 1:1:
/// - Nordic UART service UUIDs
/// - device name filter "Charge Kavach"
/// - notify on TX characteristic, write on RX characteristic
/// - parses "V:...,P:...,I:...,E:...,R:...,C:...,F:..." packets
class BleService {
  static const String serviceUuid = "6e400001-b5a3-f393-e0a9-e50e24dcca9e";
  static const String rxUuid = "6e400002-b5a3-f393-e0a9-e50e24dcca9e";
  static const String txUuid = "6e400003-b5a3-f393-e0a9-e50e24dcca9e";
  static const String namePrefix = "Charge Kavach";
  static final Guid _serviceGuid = Guid(serviceUuid);
  static final String _namePrefixLower = namePrefix.toLowerCase();

  BluetoothDevice? _device;
  BluetoothCharacteristic? _rxChar;
  BluetoothCharacteristic? _txChar;
  StreamSubscription<List<int>>? _notifySub;
  StreamSubscription<BluetoothConnectionState>? _connSub;

  final _dataController = StreamController<Map<String, String>>.broadcast();
  final _connectionController = StreamController<bool>.broadcast();

  Stream<Map<String, String>> get dataStream => _dataController.stream;
  Stream<bool> get connectionStream => _connectionController.stream;

  bool get isConnected => _device != null && _rxChar != null;

  /// Scans for and connects to a device named "Charge Kavach...".
  /// Throws on failure; caller should catch and show a message.
  Future<void> connect() async {
    if (isConnected) {
      _connectionController.add(true);
      return;
    }

    // Web Bluetooth must open requestDevice() directly from the button click.
    // Doing async support checks first can make Chrome reject or cancel the
    // chooser even when Bluetooth itself is usable.
    if (!kIsWeb) {
      await _ensureBluetoothReady();
    }

    final completer = Completer<BluetoothDevice>();
    late final StreamSubscription<List<ScanResult>> sub;

    sub = FlutterBluePlus.scanResults.listen((results) {
      for (final r in results) {
        if (_matchesChargeKavach(r)) {
          if (!completer.isCompleted) {
            completer.complete(r.device);
          }
        }
      }
    }, onError: (Object e, StackTrace stackTrace) {
      if (!completer.isCompleted) {
        completer.completeError(e, stackTrace);
      }
    });

    BluetoothDevice device;
    try {
      await FlutterBluePlus.startScan(
        withServices: kIsWeb ? [_serviceGuid] : const <Guid>[],
        withNames: kIsWeb ? [namePrefix] : const <String>[],
        withKeywords: kIsWeb ? const [] : [namePrefix],
        timeout: const Duration(seconds: 10),
        androidUsesFineLocation: false,
        webOptionalServices: [_serviceGuid],
      );
      device = await completer.future.timeout(
        const Duration(seconds: 11),
        onTimeout: () => throw Exception('Charge Kavach device not found'),
      );
    } finally {
      await FlutterBluePlus.stopScan();
      await sub.cancel();
    }

    try {
      await device.connect(timeout: const Duration(seconds: 15));
      _device = device;

      var hasReportedConnected = false;
      _connSub = device.connectionState.listen((state) {
        if (state == BluetoothConnectionState.connected) {
          hasReportedConnected = true;
        } else if (hasReportedConnected &&
            state == BluetoothConnectionState.disconnected) {
          _handleDisconnect();
        }
      });

      final services = await device.discoverServices();
      final service = services.firstWhere(
        (s) => s.uuid.toString().toLowerCase() == serviceUuid,
        orElse: () => throw Exception('Charge Kavach service not found'),
      );

      _rxChar = service.characteristics.firstWhere(
        (c) => c.uuid.toString().toLowerCase() == rxUuid,
        orElse: () =>
            throw Exception('Charge Kavach RX characteristic not found'),
      );
      _txChar = service.characteristics.firstWhere(
        (c) => c.uuid.toString().toLowerCase() == txUuid,
        orElse: () =>
            throw Exception('Charge Kavach TX characteristic not found'),
      );

      _notifySub = _txChar!.onValueReceived.listen(_onNotify);
      await _txChar!.setNotifyValue(true);

      _connectionController.add(true);
    } catch (_) {
      try {
        await device.disconnect();
      } catch (_) {
        // best-effort cleanup after a partial connection
      }
      _handleDisconnect();
      rethrow;
    }
  }

  Future<void> _ensureBluetoothReady() async {
    final supported = await FlutterBluePlus.isSupported;
    if (!supported) {
      throw Exception('Bluetooth is not supported on this device');
    }

    await _requestBluetoothPermissions();

    if (kIsWeb) return;

    if (defaultTargetPlatform == TargetPlatform.android) {
      try {
        await FlutterBluePlus.turnOn(timeout: 10);
      } catch (_) {
        // If the user cancels the Android prompt, the adapter-state check below
        // returns a clear error for the UI snackbar.
      }
    }

    final state = await FlutterBluePlus.adapterState
        .where((s) => s != BluetoothAdapterState.unknown)
        .first
        .timeout(
          const Duration(seconds: 10),
          onTimeout: () => BluetoothAdapterState.unknown,
        );

    if (state == BluetoothAdapterState.on) return;
    if (state == BluetoothAdapterState.unauthorized) {
      throw Exception('Bluetooth permission denied');
    }
    if (state == BluetoothAdapterState.unavailable) {
      throw Exception('Bluetooth is unavailable on this device');
    }
    throw Exception('Bluetooth is ${state.name}; turn it on and try again');
  }

  Future<void> _requestBluetoothPermissions() async {
    if (kIsWeb) return;

    if (defaultTargetPlatform == TargetPlatform.android) {
      final statuses = await [
        Permission.bluetoothScan,
        Permission.bluetoothConnect,
      ].request();
      if (statuses.values.any((s) => !s.isGranted)) {
        throw Exception('Bluetooth permission denied');
      }
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      final status = await Permission.bluetooth.request();
      if (!status.isGranted && !status.isLimited) {
        throw Exception('Bluetooth permission denied');
      }
    }
  }

  bool _matchesChargeKavach(ScanResult result) {
    if (kIsWeb) {
      return true;
    }

    return [
      result.advertisementData.advName,
      result.device.advName,
      result.device.platformName,
    ].any((name) => name.trim().toLowerCase().startsWith(_namePrefixLower));
  }

  void _onNotify(List<int> value) {
    final text = utf8.decode(value).trim();
    if (!text.startsWith('V:')) return;
    final Map<String, String> o = {};
    for (final part in text.split(',')) {
      final i = part.indexOf(':');
      if (i > 0) {
        o[part.substring(0, i)] = part.substring(i + 1);
      }
    }
    _dataController.add(o);
  }

  Future<bool> send(String cmd) async {
    final rxChar = _rxChar;
    if (rxChar == null) return false;

    final normalized = cmd.trim().toUpperCase();
    if (normalized.isEmpty) return false;

    try {
      await _writeCommandBytes(rxChar, utf8.encode(normalized));
      await Future<void>.delayed(const Duration(milliseconds: 60));
      try {
        await _writeCommandBytes(rxChar, const [10]);
      } catch (_) {
        // Some firmware handles each BLE write as a complete command. In that
        // case the newline terminator is only a compatibility helper.
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _writeCommandBytes(
    BluetoothCharacteristic characteristic,
    List<int> value,
  ) {
    final withoutResponse = !characteristic.properties.write &&
        characteristic.properties.writeWithoutResponse;
    return characteristic.write(
      value,
      withoutResponse: withoutResponse,
      timeout: 5,
    );
  }

  Future<void> disconnect() async {
    if (_device != null) {
      await _device!.disconnect();
    }
    _handleDisconnect();
  }

  void _handleDisconnect() {
    _notifySub?.cancel();
    _connSub?.cancel();
    _notifySub = null;
    _connSub = null;
    _device = null;
    _rxChar = null;
    _txChar = null;
    _connectionController.add(false);
  }

  void dispose() {
    _notifySub?.cancel();
    _connSub?.cancel();
    _dataController.close();
    _connectionController.close();
  }
}
