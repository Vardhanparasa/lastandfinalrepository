import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../models/app_settings.dart';
import '../models/charging_session.dart';
import '../services/ble_service.dart';
import '../services/storage_service.dart';
import '../i18n/translations.dart';

/// Central app state. Mirrors the global variables & functions in the
/// original HTML/JS app: settings, connected, last, sessionActive,
/// sStartTime, sStartEnergy, sEnergy, getSessions()/addSession(), etc.
class AppState extends ChangeNotifier {
  static const int _startGraceMs = 3000;

  final StorageService storage;
  final BleService ble = BleService();

  AppSettings settings = AppSettings();
  bool connected = false;
  Map<String, String> last = {};
  List<ChargingSession> sessions = [];

  // session tracking (mirrors sessionActive/sStartTime/sStartEnergy/sEnergy)
  bool sessionActive = false;
  int sStartTime = 0;
  double sStartEnergy = 0;
  double sEnergy = 0;
  int _lastStartCommandTime = 0;

  Timer? _ticker;
  StreamSubscription? _dataSub;
  StreamSubscription? _connSub;

  // environment warning, mirrors checkEnv()
  String? envWarningKey; // 'warnBrowser' | 'warnInsecure' | null

  AppState(this.storage) {
    settings = storage.loadSettings();
    sessions = storage.getSessions();
    _dataSub = ble.dataStream.listen(_onData);
    _connSub = ble.connectionStream.listen(_setConnected);
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (sessionActive) notifyListeners();
    });
    _checkEnv();
  }

  String get lang => settings.lang;
  String t(String key) => AppTranslations.t(lang, key);

  Future<void> _checkEnv() async {
    if (kIsWeb) {
      envWarningKey = null;
      notifyListeners();
      return;
    }

    try {
      final supported = await FlutterBluePlus.isSupported;
      if (!supported) {
        envWarningKey = 'warnBrowser';
      } else {
        envWarningKey = null;
      }
    } catch (_) {
      envWarningKey = 'warnBrowser';
    }
    notifyListeners();
  }

  // ---------------- connection ----------------
  Future<void> toggleConnect() async {
    if (connected) {
      await ble.disconnect();
      return;
    }
    try {
      await ble.connect();
    } catch (e) {
      // mirrors alert('Connect failed: ...') - surfaced via envWarningKey/snackbar by UI
      envWarningKey = null;
      notifyListeners();
      rethrow;
    }
  }

  void _setConnected(bool on) {
    if (!on && ble.isConnected) return;

    connected = on;
    if (!on) {
      if (sessionActive) _closeSession(force: true);
      last = {};
    }
    notifyListeners();
  }

  Future<void> send(String cmd) async {
    final normalized = cmd.trim().toUpperCase();
    if (normalized.isEmpty) return;

    final sent = await ble.send(normalized);
    if (!sent) return;

    if (normalized == 'START') {
      _startSessionFromCommand();
    } else if (normalized == 'STOP') {
      if (sessionActive) _closeSession(force: true);
    } else if (normalized == 'RESET') {
      if (sessionActive) _closeSession(force: true);
      sStartEnergy = _lastEnergy();
      sEnergy = 0;
    }

    notifyListeners();
  }

  // ---------------- live data / session tracking ----------------
  void _onData(Map<String, String> o) {
    connected = true;
    envWarningKey = null;
    last = o;
    _updateSession(o);
    notifyListeners();
  }

  void _updateSession(Map<String, String> o) {
    final hasOutputState = o.containsKey('R') || o.containsKey('C');
    final on = o['R'] == '1' || o['C'] == '1';
    final e = double.tryParse(o['E'] ?? '') ?? sStartEnergy;
    if (on && !sessionActive) {
      sessionActive = true;
      sStartTime = DateTime.now().millisecondsSinceEpoch;
      sStartEnergy = e;
      sEnergy = 0;
    } else if (!on && sessionActive && hasOutputState) {
      final now = DateTime.now().millisecondsSinceEpoch;
      if (now - _lastStartCommandTime >= _startGraceMs) {
        _closeSession();
      }
    }
    if (sessionActive) {
      final d = e - sStartEnergy;
      sEnergy = d > 0 ? d : 0;
    }
  }

  void _startSessionFromCommand() {
    final now = DateTime.now().millisecondsSinceEpoch;
    _lastStartCommandTime = now;
    if (sessionActive) return;

    sessionActive = true;
    sStartTime = now;
    sStartEnergy = _lastEnergy();
    sEnergy = 0;
  }

  double _lastEnergy() => double.tryParse(last['E'] ?? '') ?? 0;

  void _closeSession({bool force = false}) {
    final dur = ((DateTime.now().millisecondsSinceEpoch - sStartTime) / 1000)
        .floor()
        .clamp(0, 1 << 31);
    if (force || sEnergy > 0.0005 || dur > 0) {
      final kwh = double.parse(sEnergy.toStringAsFixed(3));
      final updated = [
        ChargingSession(t: sStartTime, dur: dur, kwh: kwh),
        ...sessions,
      ];
      if (updated.length > 300) {
        updated.removeRange(300, updated.length);
      }
      sessions = updated;
      unawaited(storage.saveSessions(updated));
    }
    sessionActive = false;
    sEnergy = 0;
  }

  Duration get currentDuration {
    if (!sessionActive) return Duration.zero;
    return Duration(
      seconds:
          ((DateTime.now().millisecondsSinceEpoch - sStartTime) / 1000).floor(),
    );
  }

  // ---------------- settings ----------------
  Future<void> setLang(String l) async {
    settings.lang = l;
    await storage.persistSettings(settings);
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    settings.theme = settings.theme == 'dark' ? 'light' : 'dark';
    await storage.persistSettings(settings);
    notifyListeners();
  }

  Future<void> saveRateAndCapacity(double rate, double capacity) async {
    settings.rate = rate;
    settings.capacity = capacity;
    await storage.persistSettings(settings);
    notifyListeners();
  }

  Future<void> resetSettings() async {
    settings = AppSettings(lang: settings.lang);
    await storage.persistSettings(settings);
    notifyListeners();
  }

  // ---------------- history ----------------
  void refreshSessions() {
    final stored = storage.getSessions();
    if (stored.isNotEmpty || sessions.isEmpty) {
      sessions = stored;
    }
    notifyListeners();
  }

  // ---------------- bill: last reading ----------------
  Future<void> saveReading(double units) => storage.saveReading(units);
  Map<String, dynamic>? getLastReading() => storage.getReading();

  @override
  void dispose() {
    _ticker?.cancel();
    _dataSub?.cancel();
    _connSub?.cancel();
    ble.dispose();
    super.dispose();
  }
}
