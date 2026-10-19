import 'package:allflow/core/providers/shared_preferences_provider.dart';
import 'package:allflow/core/theme/app_theme_preset.dart';
import 'package:allflow/dev/preview_mode.dart';
import 'package:allflow/features/settings/presentation/providers/settings_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _themeModeKey = 'settings.theme_mode';
const _themePresetKey = 'settings.theme_preset';
const _dailySummaryEnabledKey = 'settings.daily_summary_enabled';
const _dailySummaryHourKey = 'settings.daily_summary_hour';
const _dailySummaryMinuteKey = 'settings.daily_summary_minute';
const _saveSourceTextKey = 'settings.save_source_text';
const _reduceMotionKey = 'settings.reduce_motion';
const _highRefreshRateKey = 'settings.high_refresh_rate';
const _profileDisplayNameKey = 'settings.profile_display_name';
const _profileEmailKey = 'settings.profile_email';
const _reminderLeadMinutesKey = 'settings.reminder_lead_minutes';

final settingsProvider = NotifierProvider<SettingsNotifier, SettingsState>(
  SettingsNotifier.new,
  dependencies: [sharedPreferencesProvider],
);

class SettingsState {
  const SettingsState({
    required this.themeMode,
    required this.themePreset,
    required this.dailySummaryEnabled,
    required this.dailySummaryTime,
    required this.saveSourceText,
    required this.reduceMotion,
    required this.highRefreshRate,
    required this.displayName,
    required this.email,
    required this.reminderLeadMinutes,
  });

  final ThemeMode themeMode;
  final AppThemePreset themePreset;
  final bool dailySummaryEnabled;
  final TimeOfDay dailySummaryTime;
  final bool saveSourceText;
  final bool reduceMotion;
  final bool highRefreshRate;
  final String displayName;
  final String email;
  final List<int> reminderLeadMinutes;

  SettingsState copyWith({
    ThemeMode? themeMode,
    AppThemePreset? themePreset,
    bool? dailySummaryEnabled,
    TimeOfDay? dailySummaryTime,
    bool? saveSourceText,
    bool? reduceMotion,
    bool? highRefreshRate,
    String? displayName,
    String? email,
    List<int>? reminderLeadMinutes,
  }) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      themePreset: themePreset ?? this.themePreset,
      dailySummaryEnabled: dailySummaryEnabled ?? this.dailySummaryEnabled,
      dailySummaryTime: dailySummaryTime ?? this.dailySummaryTime,
      saveSourceText: saveSourceText ?? this.saveSourceText,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      highRefreshRate: highRefreshRate ?? this.highRefreshRate,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      reminderLeadMinutes: reminderLeadMinutes ?? this.reminderLeadMinutes,
    );
  }

  String get dailySummaryTimeLabel => formatTimeOfDayLabel(dailySummaryTime);
}

final class SettingsNotifier extends Notifier<SettingsState> {
  static const _defaultDisplayName = 'allflow 用户';
  static const _defaultEmail = 'hello@allflow.app';
  static const _defaultDailySummaryTime = TimeOfDay(hour: 8, minute: 0);

  String? _profileUserId;

  @override
  SettingsState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final user = _safeCurrentUser();
    _profileUserId = user?.id;
    _listenForAuthStateChanges();
    return _readState(prefs, user);
  }

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  void _listenForAuthStateChanges() {
    try {
      final subscription =
          Supabase.instance.client.auth.onAuthStateChange.listen((authState) {
        _reloadProfileForUser(authState.session?.user);
      });
      ref.onDispose(() {
        subscription.cancel();
      });
    } catch (_) {}
  }

  SettingsState _readState(SharedPreferences prefs, User? user) {
    return SettingsState(
      themeMode: _readThemeMode(prefs),
      themePreset: _readThemePreset(prefs),
      dailySummaryEnabled: prefs.getBool(_dailySummaryEnabledKey) ?? true,
      dailySummaryTime:
          _readDailySummaryTime(prefs) ?? _defaultDailySummaryTime,
      saveSourceText: prefs.getBool(_saveSourceTextKey) ?? true,
      reduceMotion: prefs.getBool(_reduceMotionKey) ?? false,
      highRefreshRate: prefs.getBool(_highRefreshRateKey) ?? true,
      displayName: _readStoredString(
            prefs,
            _profilePreferenceKey(_profileDisplayNameKey, user),
          ) ??
          _displayNameFromUser(user) ??
          _defaultDisplayName,
      email: _readStoredString(
            prefs,
            _profilePreferenceKey(_profileEmailKey, user),
          ) ??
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
      // The web preview opens in light mode, whatever the visitor's OS uses, until
      // they pick a theme themselves. The phone app keeps following the system.
      _ => kPreviewMode ? ThemeMode.light : ThemeMode.system,
    };
  }

  AppThemePreset _readThemePreset(SharedPreferences prefs) {
    return AppThemePreset.byId(prefs.getString(_themePresetKey));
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
    return normalizeReminderLeadMinutes(
        raw.map((item) => int.tryParse(item.trim())).whereType<int>().toList(),
        fallbackReminderLeadMinutes);
  }

  String? _readStoredString(SharedPreferences prefs, String key) {
    final value = prefs.getString(key)?.trim();
    if (value == null || value.isEmpty) {
      return null;
    }
    return value;
  }

  String _profilePreferenceKey(String key, User? user) {
    return user == null ? key : '$key.${user.id}';
  }

  void _reloadProfileForUser(User? user) {
    if (user?.id == _profileUserId) return;

    _profileUserId = user?.id;
    final prefs = _prefs;
    state = state.copyWith(
      displayName: _readStoredString(
            prefs,
            _profilePreferenceKey(_profileDisplayNameKey, user),
          ) ??
          _displayNameFromUser(user) ??
          _defaultDisplayName,
      email: _readStoredString(
            prefs,
            _profilePreferenceKey(_profileEmailKey, user),
          ) ??
          _emailFromUser(user) ??
          _defaultEmail,
    );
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

  Future<void> setThemePreset(AppThemePreset preset) async {
    state = state.copyWith(themePreset: preset);
    await _prefs.setString(_themePresetKey, preset.id);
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

  Future<void> setHighRefreshRate(bool value) async {
    state = state.copyWith(highRefreshRate: value);
    await _prefs.setBool(_highRefreshRateKey, value);
  }

  Future<void> setProfile({
    required String displayName,
    required String email,
  }) async {
    final user = _safeCurrentUser();
    if (user?.id != _profileUserId) {
      _reloadProfileForUser(user);
      return;
    }

    final normalizedName = displayName.trim();
    final normalizedEmail = email.trim();
    state = state.copyWith(displayName: normalizedName, email: normalizedEmail);
    final displayNameKey = _profilePreferenceKey(_profileDisplayNameKey, user);
    final emailKey = _profilePreferenceKey(_profileEmailKey, user);
    await _prefs.setString(displayNameKey, normalizedName);
    await _prefs.setString(emailKey, normalizedEmail);

    if (user == null) {
      return;
    }

    final currentUser = _safeCurrentUser();
    if (currentUser?.id != user.id) {
      _reloadProfileForUser(currentUser);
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
    final normalized =
        normalizeReminderLeadMinutes(values, fallbackReminderLeadMinutes);
    state = state.copyWith(reminderLeadMinutes: normalized);
    await _prefs.setStringList(
      _reminderLeadMinutesKey,
      normalized.map((value) => value.toString()).toList(),
    );
  }

  Future<void> resetAll() async {
    final user = _safeCurrentUser();
    final displayNameKey = _profilePreferenceKey(_profileDisplayNameKey, user);
    final emailKey = _profilePreferenceKey(_profileEmailKey, user);
    final defaultState = SettingsState(
      themeMode: ThemeMode.system,
      themePreset: AppThemePreset.blue,
      dailySummaryEnabled: true,
      dailySummaryTime: _defaultDailySummaryTime,
      saveSourceText: true,
      reduceMotion: false,
      highRefreshRate: true,
      displayName: _displayNameFromUser(user) ?? _defaultDisplayName,
      email: _emailFromUser(user) ?? _defaultEmail,
      reminderLeadMinutes: List<int>.from(fallbackReminderLeadMinutes),
    );
    state = defaultState;

    await _prefs.setString(_themeModeKey, ThemeMode.system.name);
    await _prefs.setString(_themePresetKey, AppThemePreset.blue.id);
    await _prefs.setBool(_dailySummaryEnabledKey, true);
    await _prefs.setInt(_dailySummaryHourKey, _defaultDailySummaryTime.hour);
    await _prefs.setInt(
        _dailySummaryMinuteKey, _defaultDailySummaryTime.minute);
    await _prefs.setBool(_saveSourceTextKey, true);
    await _prefs.setBool(_reduceMotionKey, false);
    await _prefs.setBool(_highRefreshRateKey, true);
    await _prefs.setString(displayNameKey, defaultState.displayName);
    await _prefs.setString(emailKey, defaultState.email);
    await _prefs.setStringList(
      _reminderLeadMinutesKey,
      defaultState.reminderLeadMinutes
          .map((value) => value.toString())
          .toList(),
    );
  }

  Future<void> resetReminders() async {
    await setReminderLeadMinutes(fallbackReminderLeadMinutes);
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
}
