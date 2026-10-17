import 'dart:convert';

import 'package:allflow/core/providers/shared_preferences_provider.dart';
import 'package:allflow/features/tasks/domain/task_category_rule_matcher.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final personalCategoryRuleStoreProvider = Provider<PersonalCategoryRuleStore>(
  (ref) => PersonalCategoryRuleStore(ref.watch(sharedPreferencesProvider)),
);

/// Remembers the user's manual category corrections on this device only.
class PersonalCategoryRuleStore {
  PersonalCategoryRuleStore(this._prefs, {DateTime Function()? now})
      : _now = now ?? DateTime.now;

  static const storageKey = 'personal_category_rules';
  static const maxEntries = 200;
  static const minPatternLength = 2;

  final SharedPreferences _prefs;
  final DateTime Function() _now;

  static String normalizeTitle(String title) {
    return TaskCategoryRuleMatcher.normalize(title)
        .replaceAll(RegExp(r'[\p{P}\p{S}]+$', unicode: true), '');
  }

  Future<void> record(String title, String categoryKey) async {
    final pattern = normalizeTitle(title);
    if (pattern.length < minPatternLength) return;
    final rules = _load()..removeWhere((rule) => rule.pattern == pattern);
    rules.add(_Rule(pattern, categoryKey, _now()));
    if (rules.length > maxEntries) {
      rules.sort((a, b) => a.updatedAt.compareTo(b.updatedAt));
      rules.removeRange(0, rules.length - maxEntries);
    }
    await _save(rules);
  }

  Future<void> remove(String title) async {
    final pattern = normalizeTitle(title);
    final rules = _load();
    final before = rules.length;
    rules.removeWhere((rule) => rule.pattern == pattern);
    if (rules.length != before) await _save(rules);
  }

  /// Returns the category key of the exact match, else of the longest
  /// pattern contained in the title.
  String? match(String title) {
    final text = normalizeTitle(title);
    if (text.length < minPatternLength) return null;
    _Rule? best;
    for (final rule in _load()) {
      if (rule.pattern == text) return rule.categoryKey;
      if (text.contains(rule.pattern) &&
          (best == null || rule.pattern.length > best.pattern.length)) {
        best = rule;
      }
    }
    return best?.categoryKey;
  }

  Future<void> clear() => _prefs.remove(storageKey);

  List<_Rule> _load() {
    final raw = _prefs.getString(storageKey);
    if (raw == null) return [];
    try {
      return [
        for (final item in jsonDecode(raw) as List)
          if (_Rule.tryParse(item) case final rule?) rule,
      ];
    } catch (_) {
      return [];
    }
  }

  Future<void> _save(List<_Rule> rules) {
    return _prefs.setString(
      storageKey,
      jsonEncode([for (final rule in rules) rule.toJson()]),
    );
  }
}

class _Rule {
  const _Rule(this.pattern, this.categoryKey, this.updatedAt);

  final String pattern;
  final String categoryKey;
  final DateTime updatedAt;

  static _Rule? tryParse(Object? json) {
    if (json is! Map) return null;
    final pattern = json['pattern'];
    final key = json['categoryKey'];
    final updatedAt = DateTime.tryParse('${json['updatedAt']}');
    if (pattern is! String ||
        pattern.length < PersonalCategoryRuleStore.minPatternLength ||
        key is! String ||
        updatedAt == null) {
      return null;
    }
    return _Rule(pattern, key, updatedAt);
  }

  Map<String, Object> toJson() => {
        'pattern': pattern,
        'categoryKey': categoryKey,
        'updatedAt': updatedAt.toIso8601String(),
      };
}
