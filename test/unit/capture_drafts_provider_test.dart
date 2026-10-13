import 'dart:async';
import 'dart:convert';

import 'package:allflow/core/providers/shared_preferences_provider.dart';
import 'package:allflow/features/capture/presentation/providers/capture_drafts_provider.dart';
import 'package:allflow/models/task.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('migrates legacy drafts and isolates snapshots by account', () async {
    SharedPreferences.setMockInitialValues({
      'capture.drafts': jsonEncode([
        {
          'id': 'draft-a',
          'userId': 'user-a',
          'title': 'A 的私有草稿',
          'dueAt': '2026-10-12T09:00:00.000',
        },
      ]),
      'capture.source_text': 'A 的原始输入',
      'capture.ai_raw_response': 'A 的 AI 响应',
    });
    final prefs = await SharedPreferences.getInstance();
    final authChanges = StreamController<String>.broadcast();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        captureDraftsProvider.overrideWith(
          () => _AuthScopedCaptureDraftsNotifier(
            initialUserId: 'user-a',
            authChanges: authChanges.stream,
          ),
        ),
      ],
    );
    addTearDown(() {
      container.dispose();
      authChanges.close();
    });

    final accountA = container.read(captureDraftsProvider);
    expect(accountA.drafts.single.title, 'A 的私有草稿');
    expect(accountA.sourceText, 'A 的原始输入');
    expect(accountA.aiRawResponse, 'A 的 AI 响应');

    authChanges.add('user-b');
    await _flushAuthChange();
    expect(container.read(captureDraftsProvider).drafts, isEmpty);
    expect(container.read(captureDraftsProvider).sourceText, isNull);
    expect(container.read(captureDraftsProvider).aiRawResponse, isNull);

    final savedForB = container.read(captureDraftsProvider.notifier).setDrafts(
      [_task('draft-b', 'user-b', 'B 的草稿')],
      sourceText: 'B 的原始输入',
      aiRawResponse: 'B 的 AI 响应',
    );
    expect(savedForB, isTrue);
    container.read(captureDraftsProvider.notifier).updateDraft(
          0,
          _task('draft-a', 'user-a', '跨账号篡改'),
        );
    expect(
      container.read(captureDraftsProvider).drafts.single.title,
      'B 的草稿',
    );

    authChanges.add('user-a');
    await _flushAuthChange();
    final restoredA = container.read(captureDraftsProvider);
    expect(restoredA.drafts.single.title, 'A 的私有草稿');
    expect(restoredA.sourceText, 'A 的原始输入');
    expect(restoredA.aiRawResponse, 'A 的 AI 响应');

    authChanges.add('user-b');
    await _flushAuthChange();
    final restoredB = container.read(captureDraftsProvider);
    expect(restoredB.drafts.single.title, 'B 的草稿');
    expect(restoredB.sourceText, 'B 的原始输入');
    expect(restoredB.aiRawResponse, 'B 的 AI 响应');
    expect(prefs.containsKey('capture.drafts'), isFalse);
  });

  test('late parsing result is stored only for its captured account', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final authChanges = StreamController<String>.broadcast();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        captureDraftsProvider.overrideWith(
          () => _AuthScopedCaptureDraftsNotifier(
            initialUserId: 'user-a',
            authChanges: authChanges.stream,
          ),
        ),
      ],
    );
    addTearDown(() {
      container.dispose();
      authChanges.close();
    });

    container.read(captureDraftsProvider);
    authChanges.add('user-b');
    await _flushAuthChange();

    final storedForA = container.read(captureDraftsProvider.notifier).setDrafts(
      [_task('draft-a', 'user-a', 'A 的延迟结果')],
      sourceText: 'A 的延迟输入',
      aiRawResponse: 'A 的延迟响应',
      userId: 'user-a',
    );
    expect(storedForA, isFalse);
    expect(container.read(captureDraftsProvider).drafts, isEmpty);

    authChanges.add('user-a');
    await _flushAuthChange();
    final restoredA = container.read(captureDraftsProvider);
    expect(restoredA.drafts.single.title, 'A 的延迟结果');
    expect(restoredA.sourceText, 'A 的延迟输入');
    expect(restoredA.aiRawResponse, 'A 的延迟响应');
  });
}

Task _task(String id, String userId, String title) => Task(
      id: id,
      userId: userId,
      title: title,
      dueAt: DateTime(2026, 10, 12, 9),
    );

Future<void> _flushAuthChange() async {
  await Future<void>.delayed(Duration.zero);
  await Future<void>.delayed(Duration.zero);
}

class _AuthScopedCaptureDraftsNotifier extends CaptureDraftsNotifier {
  _AuthScopedCaptureDraftsNotifier({
    required this.initialUserId,
    required this.authChanges,
  });

  final String initialUserId;
  final Stream<String> authChanges;

  @override
  String get currentUserId => initialUserId;

  @override
  Stream<String> get authUserChanges => authChanges;
}
