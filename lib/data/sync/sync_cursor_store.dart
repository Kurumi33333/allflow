import 'package:shared_preferences/shared_preferences.dart';

class SyncCursorStore {
  SyncCursorStore(this._prefs);

  final SharedPreferences _prefs;

  static const _prefix = 'sync.cursor';

  String _key({
    required String userId,
    required String entityType,
  }) {
    return '$_prefix.$userId.$entityType';
  }

  DateTime? readCursor({
    required String userId,
    required String entityType,
  }) {
    final raw = _prefs.getString(
      _key(userId: userId, entityType: entityType),
    );
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }

  Future<bool> writeCursor({
    required String userId,
    required String entityType,
    required DateTime value,
  }) {
    return _prefs.setString(
      _key(userId: userId, entityType: entityType),
      value.toIso8601String(),
    );
  }

  bool hasAnyCursorForUser(String userId) {
    final keys = _prefs.getKeys();
    final prefix = '$_prefix.$userId.';
    return keys.any((key) => key.startsWith(prefix));
  }
}
