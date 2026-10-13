import 'dart:convert';

import 'package:allflow/core/providers/shared_preferences_provider.dart';
import 'package:allflow/features/settings/presentation/providers/settings_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: depend_on_referenced_packages
import 'package:http/http.dart' as http;
// ignore: depend_on_referenced_packages
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final accounts = <String, Map<String, String>>{
    'user-a@example.com': {
      'id': 'user-a',
      'email': 'user-a@example.com',
      'displayName': 'User A',
    },
    'user-b@example.com': {
      'id': 'user-b',
      'email': 'user-b@example.com',
      'displayName': 'User B',
    },
  };
  final tokenOwners = <String, String>{};
  final profileUpdates = <Map<String, String>>[];

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({'settings.theme_mode': 'dark'});
    await Supabase.initialize(
      url: 'http://localhost:54321',
      anonKey: 'test-anon-key',
      debug: false,
      authOptions: const FlutterAuthClientOptions(
        autoRefreshToken: false,
        detectSessionInUri: false,
      ),
      httpClient: MockClient((request) async {
        if (request.url.path.endsWith('/token')) {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          final account = accounts[body['email'] as String]!;
          final token = 'access-${account['id']}';
          tokenOwners[token] = account['id']!;
          return http.Response(
            jsonEncode({
              'access_token': token,
              'token_type': 'bearer',
              'expires_in': 3600,
              'refresh_token': 'refresh-${account['id']}',
              'user': _userJson(
                id: account['id']!,
                email: account['email']!,
                displayName: account['displayName']!,
              ),
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }

        if (request.url.path.endsWith('/user') && request.method == 'PUT') {
          final token = request.headers.entries
              .firstWhere((entry) => entry.key.toLowerCase() == 'authorization')
              .value
              .replaceFirst('Bearer ', '');
          final userId = tokenOwners[token]!;
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          final metadata = body['data'] as Map<String, dynamic>;
          final email = body['email'] as String;
          final displayName = metadata['display_name'] as String;
          profileUpdates.add({
            'userId': userId,
            'email': email,
            'displayName': displayName,
          });
          return http.Response(
            jsonEncode(
              _userJson(
                id: userId,
                email: email,
                displayName: displayName,
              ),
            ),
            200,
            headers: {'content-type': 'application/json'},
          );
        }

        return http.Response('{}', 404);
      }),
    );
  });

  tearDownAll(() async {
    await Supabase.instance.dispose();
  });

  test('profile cache follows auth UID changes without resetting preferences',
      () async {
    final prefs = await SharedPreferences.getInstance();
    final auth = Supabase.instance.client.auth;
    await auth.signInWithPassword(
      email: 'user-a@example.com',
      password: 'test-password',
    );

    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);
    final notifier = container.read(settingsProvider.notifier);

    expect(container.read(settingsProvider).displayName, 'User A');
    expect(container.read(settingsProvider).email, 'user-a@example.com');

    await notifier.setProfile(
      displayName: 'A saved profile',
      email: 'a.saved@example.com',
    );
    expect(
      prefs.getString('settings.profile_display_name.user-a'),
      'A saved profile',
    );
    expect(
      prefs.getString('settings.profile_email.user-a'),
      'a.saved@example.com',
    );
    expect(prefs.getString('settings.profile_display_name'), isNull);
    expect(prefs.getString('settings.profile_email'), isNull);

    await auth.signInWithPassword(
      email: 'user-b@example.com',
      password: 'test-password',
    );
    await Future<void>.delayed(Duration.zero);

    expect(container.read(settingsProvider).displayName, 'User B');
    expect(container.read(settingsProvider).email, 'user-b@example.com');
    expect(container.read(settingsProvider).themeMode, ThemeMode.dark);

    await notifier.setProfile(
      displayName: 'B saved profile',
      email: 'b.saved@example.com',
    );

    expect(
      prefs.getString('settings.profile_display_name.user-b'),
      'B saved profile',
    );
    expect(
      prefs.getString('settings.profile_email.user-b'),
      'b.saved@example.com',
    );
    expect(
      prefs.getString('settings.profile_display_name.user-a'),
      'A saved profile',
    );
    expect(
      prefs.getString('settings.profile_email.user-a'),
      'a.saved@example.com',
    );
    expect(prefs.getString('settings.profile_display_name'), isNull);
    expect(prefs.getString('settings.profile_email'), isNull);
    expect(profileUpdates.last, {
      'userId': 'user-b',
      'email': 'b.saved@example.com',
      'displayName': 'B saved profile',
    });

    await auth.signInWithPassword(
      email: 'user-a@example.com',
      password: 'test-password',
    );
    await Future<void>.delayed(Duration.zero);

    expect(container.read(settingsProvider).displayName, 'A saved profile');
    expect(container.read(settingsProvider).email, 'a.saved@example.com');
    expect(container.read(settingsProvider).themeMode, ThemeMode.dark);

    await auth.signInWithPassword(
      email: 'user-b@example.com',
      password: 'test-password',
    );
    await Future<void>.delayed(Duration.zero);

    expect(container.read(settingsProvider).displayName, 'B saved profile');
    expect(container.read(settingsProvider).email, 'b.saved@example.com');
    expect(container.read(settingsProvider).themeMode, ThemeMode.dark);
  });
}

Map<String, Object?> _userJson({
  required String id,
  required String email,
  required String displayName,
}) {
  return {
    'id': id,
    'aud': 'authenticated',
    'email': email,
    'app_metadata': {
      'provider': 'email',
      'providers': ['email']
    },
    'user_metadata': {'display_name': displayName},
    'created_at': '2026-01-01T00:00:00.000Z',
  };
}
