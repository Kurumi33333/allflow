import 'dart:convert';

import 'package:allflow/core/providers/shared_preferences_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final spaceAccentColorsProvider =
    NotifierProvider<SpaceAccentColorsNotifier, Map<String, int>>(
  SpaceAccentColorsNotifier.new,
  dependencies: [sharedPreferencesProvider],
);

class SpaceAccentColorsNotifier extends Notifier<Map<String, int>> {
  static const storageKey = 'spaces.accent_colors.v1';

  @override
  Map<String, int> build() {
    final raw = ref.watch(sharedPreferencesProvider).getString(storageKey);
    if (raw == null || raw.isEmpty) return const {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return {
        for (final entry in decoded.entries)
          if (entry.value is num) entry.key: (entry.value as num).toInt(),
      };
    } on FormatException {
      return const {};
    } on TypeError {
      return const {};
    }
  }

  Future<void> setColor(String spaceId, int? colorValue) async {
    final next = Map<String, int>.of(state);
    if (colorValue == null) {
      next.remove(spaceId);
    } else {
      next[spaceId] = colorValue;
    }
    state = next;
    await ref.read(sharedPreferencesProvider).setString(
          storageKey,
          jsonEncode(state),
        );
  }
}
