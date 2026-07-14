import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/charging_session.dart';
import '../models/app_settings.dart';

/// Mirrors the localStorage keys used in the original HTML app:
/// kavach_sessions, kavach_settings, kavach_reading
class StorageService {
  static const kSessions = 'kavach_sessions';
  static const kSettings = 'kavach_settings';
  static const kReading = 'kavach_reading';

  final SharedPreferences prefs;
  StorageService(this.prefs);

  static Future<StorageService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService(prefs);
  }

  // ----- settings -----
  AppSettings loadSettings() {
    final raw = prefs.getString(kSettings);
    if (raw == null) return AppSettings();
    try {
      return AppSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return AppSettings();
    }
  }

  Future<void> persistSettings(AppSettings s) async {
    await prefs.setString(kSettings, jsonEncode(s.toJson()));
  }

  // ----- sessions -----
  List<ChargingSession> getSessions() {
    final raw = prefs.getString(kSessions);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => ChargingSession.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveSessions(List<ChargingSession> sessions) async {
    await prefs.setString(
      kSessions,
      jsonEncode(sessions.map((s) => s.toJson()).toList()),
    );
  }

  Future<void> addSession(ChargingSession s) async {
    final a = getSessions();
    a.insert(0, s);
    if (a.length > 300) {
      a.removeRange(300, a.length);
    }
    await saveSessions(a);
  }

  // ----- last meter reading (for bill screen) -----
  Future<void> saveReading(double units) async {
    await prefs.setString(
      kReading,
      jsonEncode({'u': units, 't': DateTime.now().millisecondsSinceEpoch}),
    );
  }

  Map<String, dynamic>? getReading() {
    final raw = prefs.getString(kReading);
    if (raw == null) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }
}
