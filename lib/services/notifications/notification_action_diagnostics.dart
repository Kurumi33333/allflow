import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class NotificationActionDiagnostic {
  const NotificationActionDiagnostic({
    required this.actionId,
    required this.outcome,
    required this.handledAt,
    this.taskId,
    this.error,
  });

  final String actionId;
  final String outcome;
  final DateTime handledAt;
  final String? taskId;
  final String? error;

  Map<String, Object?> toJson() {
    return {
      'actionId': actionId,
      'outcome': outcome,
      'handledAt': handledAt.toIso8601String(),
      'taskId': taskId,
      'error': error,
    };
  }

  static NotificationActionDiagnostic? fromJson(Map<String, Object?> json) {
    final actionId = json['actionId'];
    final outcome = json['outcome'];
    final handledAtRaw = json['handledAt'];
    if (actionId is! String || outcome is! String || handledAtRaw is! String) {
      return null;
    }
    final handledAt = DateTime.tryParse(handledAtRaw);
    if (handledAt == null) return null;
    return NotificationActionDiagnostic(
      actionId: actionId,
      outcome: outcome,
      handledAt: handledAt,
      taskId: json['taskId'] as String?,
      error: json['error'] as String?,
    );
  }
}

abstract final class NotificationActionDiagnosticsStore {
  const NotificationActionDiagnosticsStore._();

  static const _lastActionKey = 'notifications.last_action_diagnostic';

  static Future<void> save(NotificationActionDiagnostic diagnostic) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastActionKey, jsonEncode(diagnostic.toJson()));
  }

  static Future<NotificationActionDiagnostic?> loadLast() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_lastActionKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      return NotificationActionDiagnostic.fromJson(
        Map<String, Object?>.from(decoded),
      );
    } catch (_) {
      return null;
    }
  }
}
