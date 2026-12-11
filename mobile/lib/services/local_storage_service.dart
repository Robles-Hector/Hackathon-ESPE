import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/alert_preferences_model.dart';
import '../models/community_report_model.dart';
import '../models/location_model.dart';
import '../models/query_history_model.dart';

/// Servicio de almacenamiento local para historial de consultas, reportes
/// comunitarios (HU10), preferencias de avisos (HU11), última ubicación
/// monitoreada y estado de primer plano de la app.
class LocalStorageService {
  static const String _reportsKey = 'alerta_nino_community_reports_v1';
  static const String _historyKey = 'alerta_nino_query_history_v1';
  static const String _alertPrefsKey = 'alerta_nino_alert_prefs_v1';
  static const String _monitoredLocationKey =
      'alerta_nino_monitored_location_v1';
  static const String _appForegroundKey = 'alerta_nino_app_in_foreground_v1';
  static const int maxHistoryItems = 8;

  final Future<SharedPreferences> Function() _prefsProvider;

  const LocalStorageService({
    Future<SharedPreferences> Function()? prefsProvider,
  }) : _prefsProvider = prefsProvider ?? SharedPreferences.getInstance;

  Future<List<CommunityReport>> loadCommunityReports() async {
    try {
      final prefs = await _prefsProvider();
      final raw = prefs.getString(_reportsKey);
      if (raw == null || raw.isEmpty) return const [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(CommunityReport.fromJson)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveCommunityReports(List<CommunityReport> reports) async {
    try {
      final prefs = await _prefsProvider();
      final encoded = jsonEncode(reports.map((r) => r.toJson()).toList());
      await prefs.setString(_reportsKey, encoded);
    } catch (_) {
      // Fallo silencioso en entornos sin almacenamiento disponible
    }
  }

  Future<List<QueryHistoryEntry>> loadQueryHistory() async {
    try {
      final prefs = await _prefsProvider();
      final raw = prefs.getString(_historyKey);
      if (raw == null || raw.isEmpty) return const [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(QueryHistoryEntry.fromJson)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<List<QueryHistoryEntry>> recordQueryHistory(
    QueryHistoryEntry entry,
  ) async {
    final current = await loadQueryHistory();
    final filtered = current.where((item) {
      final sameCoords =
          (item.location.latitude - entry.location.latitude).abs() < 0.001 &&
              (item.location.longitude - entry.location.longitude).abs() <
                  0.001;
      return !sameCoords;
    }).toList();

    final updated = [entry, ...filtered].take(maxHistoryItems).toList();
    try {
      final prefs = await _prefsProvider();
      final encoded = jsonEncode(updated.map((e) => e.toJson()).toList());
      await prefs.setString(_historyKey, encoded);
    } catch (_) {
      // Sin persistencia disponible; devuelve lista en memoria
    }
    return updated;
  }

  Future<AlertPreferences> loadAlertPreferences() async {
    try {
      final prefs = await _prefsProvider();
      final raw = prefs.getString(_alertPrefsKey);
      if (raw == null || raw.isEmpty) return const AlertPreferences();
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return const AlertPreferences();
      return AlertPreferences.fromJson(decoded);
    } catch (_) {
      return const AlertPreferences();
    }
  }

  Future<void> saveAlertPreferences(AlertPreferences preferences) async {
    try {
      final prefs = await _prefsProvider();
      await prefs.setString(_alertPrefsKey, jsonEncode(preferences.toJson()));
    } catch (_) {
      // Fallo silencioso en entornos sin almacenamiento disponible
    }
  }

  Future<void> saveMonitoredLocation(AppLocation location) async {
    try {
      final prefs = await _prefsProvider();
      await prefs.setString(
        _monitoredLocationKey,
        jsonEncode({
          'name': location.name,
          'province': location.province,
          'latitude': location.latitude,
          'longitude': location.longitude,
          'isCurrentGps': location.isCurrentGps,
        }),
      );
    } catch (_) {
      // Fallo silencioso
    }
  }

  Future<AppLocation?> loadMonitoredLocation() async {
    try {
      final prefs = await _prefsProvider();
      final raw = prefs.getString(_monitoredLocationKey);
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      return AppLocation(
        name: (decoded['name'] as String?) ?? 'Localidad',
        province: (decoded['province'] as String?) ?? '',
        latitude: (decoded['latitude'] as num?)?.toDouble() ?? 0.0,
        longitude: (decoded['longitude'] as num?)?.toDouble() ?? 0.0,
        isCurrentGps: (decoded['isCurrentGps'] as bool?) ?? false,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> setAppInForeground(bool inForeground) async {
    try {
      final prefs = await _prefsProvider();
      await prefs.setBool(_appForegroundKey, inForeground);
    } catch (_) {
      // Fallo silencioso
    }
  }

  Future<bool> isAppInForeground() async {
    try {
      final prefs = await _prefsProvider();
      await prefs.reload();
      return prefs.getBool(_appForegroundKey) ?? false;
    } catch (_) {
      return false;
    }
  }
}
