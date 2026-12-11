import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/alert_preferences_model.dart';
import '../models/community_report_model.dart';
import '../models/query_history_model.dart';

/// Servicio de almacenamiento local para historial de consultas, reportes
/// comunitarios (HU10) y preferencias de avisos preventivos (HU11).
class LocalStorageService {
  static const String _reportsKey = 'alerta_nino_community_reports_v1';
  static const String _historyKey = 'alerta_nino_query_history_v1';
  static const String _alertPrefsKey = 'alerta_nino_alert_prefs_v1';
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
}
