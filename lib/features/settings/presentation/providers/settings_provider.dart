import 'package:allflow/core/providers/shared_preferences_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _themeModeKey = 'settings.theme_mode';
const _dailySummaryEnabledKey = 'settings.daily_summary_enabled';
const _dailySummaryHourKey = 'settings.daily_summary_hour';
const _dailySummaryMinuteKey = 'settings.daily_summary_minute';
const _saveSourceTextKey = 'settings.save_source_text';
const _reduceMotionKey = 'settings.reduce_motion';
const _profileDisplayNameKey = 'settings.profile_display_name';
const _profileEmailKey = 'settings.profile_email';
const _reminderLeadMinutesKey = 'settings.reminder_lead_minutes';

final settingsProvider =
    NotifierProvider<SettingsNotifier, SettingsState>(SettingsNotifier.new);

class SettingsState {
  const SettingsState({
    required this.themeMode,
    required this.dailySummaryEnabled,
    required this.dailySummaryTime,
    required this.saveSourceText,
    required this.reduceMotion,
    required this.displayName,
    required this.email,
    required this.reminderLeadMinutes,
  });

  final ThemeMode themeMode;
  final bool dailySummaryEnabled;
  final TimeOfDay dailySummaryTime;
  final bool saveSourceText;
  final bool reduceMotion;
  final String displayName;
  final String email;
  final List<int> reminderLeadMinutes;

  SettingsState copyWith({
    ThemeMode? themeMode,
    bool? dailySummaryEnabled,
    TimeOfDay? dailySummaryTime,
    bool? saveSourceText,
    bool? reduceMotion,
    String? displayName,
    String? email,
    List<int>? reminderLeadMinutes,
  }) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      dailySummaryEnabled: dailySummaryEnabled ?? this.dailySummaryEnabled,
      dailySummaryTime: dailySummaryTime ?? this.dailySummaryTime,
      saveSourceText: saveSourceText ?? this.saveSourceText,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      reminderLeadMinutes: reminderLeadMinutes ?? this.reminderLeadMinutes,
    );
  }

  String get themeLabel => switch (themeMode) {
        ThemeMode.system => '跟随系统',
        ThemeMode.light => '浅色模式',
        ThemeMode.dark => '深色模式',
      };

  String get dailySummaryTimeLabel => _formatTimeOfDay(dailySummaryTime);

  String get reminderSummary {
    if (reminderLeadMinutes.isEmpty) {
      return '暂无默认提醒';
    }
    return reminderLeadMinutes.map(formatReminderLead).join('、');
  }
}

final class SettingsNotifier extends Notifier<SettingsState> {
  static const _defaultDisplayName = '校园先行者';
  static const _defaultEmail = 'campus.todo@university.edu';
  static const _defaultReminderLeadMinutes = <int>[1440, 120];
  static const _defaultDailySummaryTime = TimeOfDay(hour: 8, minute: 0);

  @override
  SettingsState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return _readState(prefs);
  }

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  SettingsState _readState(SharedPreferences prefs) {
    final user = _safeCurrentUser();
    return SettingsState(
      themeMode: _readThemeMode(prefs),
      dailySummaryEnabled: prefs.getBool(_dailySummaryEnabledKey) ?? true,
      dailySummaryTime:
          _readDailySummaryTime(prefs) ?? _defaultDailySummaryTime,
      saveSourceText: prefs.getBool(_saveSourceTextKey) ?? true,
      reduceMotion: prefs.getBool(_reduceMotionKey) ?? false,
      displayName: _readStoredString(prefs, _profileDisplayNameKey) ??
          _displayNameFromUser(user) ??
          _defaultDisplayName,
      email: _readStoredString(prefs, _profileEmailKey) ??
          _emailFromUser(user) ??
          _defaultEmail,
      reminderLeadMinutes: _readReminderLeadMinutes(prefs),
    );
  }

  ThemeMode _readThemeMode(SharedPreferences prefs) {
    final raw = prefs.getString(_themeModeKey);
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  TimeOfDay? _readDailySummaryTime(SharedPreferences prefs) {
    final hour = prefs.getInt(_dailySummaryHourKey);
    final minute = prefs.getInt(_dailySummaryMinuteKey);
    if (hour == null || minute == null) {
      return null;
    }
    return TimeOfDay(hour: hour.clamp(0, 23), minute: minute.clamp(0, 59));
  }

  List<int> _readReminderLeadMinutes(SharedPreferences prefs) {
    final raw = prefs.getStringList(_reminderLeadMinutesKey) ?? const [];
    final values = <int>{};
    for (final item in raw) {
      final value = int.tryParse(item.trim());
      if (value != null && value >= 0) {
        values.add(value);
      }
    }
    if (values.isEmpty) {
      return List<int>.from(_defaultReminderLeadMinutes);
    }
    final sorted = values.toList()..sort();
    return sorted;
  }

  String? _readStoredString(SharedPreferences prefs, String key) {
    final value = prefs.getString(key)?.trim();
    if (value == null || value.isEmpty) {
      return null;
    }
    return value;
  }

  User? _safeCurrentUser() {
    try {
      return Supabase.instance.client.auth.currentUser;
    } catch (_) {
      return null;
    }
  }

  String? _displayNameFromUser(User? user) {
    final metadata = user?.userMetadata;
    if (metadata == null) {
      return null;
    }
    for (final key in ['display_name', 'name', 'full_name']) {
      final value = metadata[key];
      if (value is String && value.trim().isNotEmpty) {
        return value.trim();
      }
    }
    return null;
  }

  String? _emailFromUser(User? user) {
    final email = user?.email?.trim();
    if (email == null || email.isEmpty) {
      return null;
    }
    return email;
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _prefs.setString(_themeModeKey, mode.name);
  }

  Future<void> setDailySummaryEnabled(bool value) async {
    state = state.copyWith(dailySummaryEnabled: value);
    await _prefs.setBool(_dailySummaryEnabledKey, value);
  }

  Future<void> setDailySummaryTime(TimeOfDay value) async {
    state = state.copyWith(dailySummaryTime: value);
    await _prefs.setInt(_dailySummaryHourKey, value.hour);
    await _prefs.setInt(_dailySummaryMinuteKey, value.minute);
  }

  Future<void> setSaveSourceText(bool value) async {
    state = state.copyWith(saveSourceText: value);
    await _prefs.setBool(_saveSourceTextKey, value);
  }

  Future<void> setReduceMotion(bool value) async {
    state = state.copyWith(reduceMotion: value);
    await _prefs.setBool(_reduceMotionKey, value);
  }

  Future<void> setProfile({
    required String displayName,
    required String email,
  }) async {
    final normalizedName = displayName.trim();
    final normalizedEmail = email.trim();
    state = state.copyWith(displayName: normalizedName, email: normalizedEmail);
    await _prefs.setString(_profileDisplayNameKey, normalizedName);
    await _prefs.setString(_profileEmailKey, normalizedEmail);

    final user = _safeCurrentUser();
    if (user == null) {
      return;
    }

    await Supabase.instance.client.auth.updateUser(
      UserAttributes(
        email: normalizedEmail,
        data: {'display_name': normalizedName},
      ),
    );
  }

  Future<void> setReminderLeadMinutes(List<int> values) async {
    final normalized = _normalizeLeadMinutes(values);
    state = state.copyWith(reminderLeadMinutes: normalized);
    await _prefs.setStringList(
      _reminderLeadMinutesKey,
      normalized.map((value) => value.toString()).toList(),
    );
  }

  Future<void> resetAll() async {
    final user = _safeCurrentUser();
    final defaultState = SettingsState(
      themeMode: ThemeMode.system,
      dailySummaryEnabled: true,
      dailySummaryTime: _defaultDailySummaryTime,
      saveSourceText: true,
      reduceMotion: false,
      displayName: _displayNameFromUser(user) ?? _defaultDisplayName,
      email: _emailFromUser(user) ?? _defaultEmail,
      reminderLeadMinutes: List<int>.from(_defaultReminderLeadMinutes),
    );
    state = defaultState;

    await _prefs.setString(_themeModeKey, ThemeMode.system.name);
    await _prefs.setBool(_dailySummaryEnabledKey, true);
    await _prefs.setInt(_dailySummaryHourKey, _defaultDailySummaryTime.hour);
    await _prefs.setInt(_dailySummaryMinuteKey, _defaultDailySummaryTime.minute);
    await _prefs.setBool(_saveSourceTextKey, true);
    await _prefs.setBool(_reduceMotionKey, false);
    await _prefs.setString(_profileDisplayNameKey, defaultState.displayName);
    await _prefs.setString(_profileEmailKey, defaultState.email);
    await _prefs.setStringList(
      _reminderLeadMinutesKey,
      defaultState.reminderLeadMinutes.map((value) => value.toString()).toList(),
    );
  }

  Future<void> resetReminders() async {
    await setReminderLeadMinutes(_defaultReminderLeadMinutes);
  }

  Future<void> resetProfile() async {
    final user = _safeCurrentUser();
    await setProfile(
      displayName: _displayNameFromUser(user) ?? _defaultDisplayName,
      email: _emailFromUser(user) ?? _defaultEmail,
    );
  }

  Future<void> resetThemeMode() async {
    await setThemeMode(ThemeMode.system);
  }

  Future<void> resetDailySummary() async {
    await setDailySummaryEnabled(true);
    await setDailySummaryTime(_defaultDailySummaryTime);
  }

  Future<void> resetSaveSourceText() async {
    await setSaveSourceText(true);
  }

  List<int> _normalizeLeadMinutes(List<int> values) {
    final normalized = <int>{};
    for (final value in values) {
      if (value >= 0) {
        normalized.add(value);
      }
    }
    final sorted = normalized.toList()..sort();
    return sorted.isEmpty
        ? List<int>.from(_defaultReminderLeadMinutes)
        : sorted;
  }
}

String formatReminderLead(int minutes) {
  final normalized = minutes < 0 ? 0 : minutes;
  final days = normalized ~/ (60 * 24);
  final hours = (normalized % (60 * 24)) ~/ 60;
  final mins = normalized % 60;
  final parts = <String>[];
  if (days > 0) {
    parts.add('$days 天');
  }
  if (hours > 0) {
    parts.add('$hours 小时');
  }
  if (mins > 0 || parts.isEmpty) {
    parts.add('$mins 分钟');
  }
  return '提前 ${parts.join(' ')}';
}

String _formatTimeOfDay(TimeOfDay time) {
  final hour = time.hour.toString().padLeft(2, '0');
  final minute = time.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}
