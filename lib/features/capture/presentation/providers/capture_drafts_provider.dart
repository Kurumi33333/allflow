import 'dart:async';
import 'dart:convert';

import 'package:allflow/core/auth/current_user.dart';
import 'package:allflow/core/logging/app_log.dart';
import 'package:allflow/core/providers/shared_preferences_provider.dart';
import 'package:allflow/models/task.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _legacyCaptureDraftsKey = 'capture.drafts';
const _legacyCaptureSourceTextKey = 'capture.source_text';
const _legacyCaptureProcessingKey = 'capture.processing';
const _legacyCaptureAiRawResponseKey = 'capture.ai_raw_response';
const _captureSnapshotKeyPrefix = 'capture.drafts.v2.';

class CaptureDraftState {
  const CaptureDraftState({
    this.drafts = const [],
    this.isProcessing = false,
    this.sourceText,
    this.aiRawResponse,
  });

  final List<Task> drafts;
  final bool isProcessing;
  final String? sourceText;
  final String? aiRawResponse;

  CaptureDraftState copyWith({
    List<Task>? drafts,
    bool? isProcessing,
    String? sourceText,
    String? aiRawResponse,
  }) {
    return CaptureDraftState(
      drafts: drafts ?? this.drafts,
      isProcessing: isProcessing ?? this.isProcessing,
      sourceText: sourceText ?? this.sourceText,
      aiRawResponse: aiRawResponse ?? this.aiRawResponse,
    );
  }
}

final captureDraftsProvider =
    NotifierProvider<CaptureDraftsNotifier, CaptureDraftState>(
  CaptureDraftsNotifier.new,
  dependencies: [sharedPreferencesProvider],
);

class CaptureDraftsNotifier extends Notifier<CaptureDraftState> {
  late String _activeUserId;
  late Future<void> _migrationFuture;
  StreamSubscription<String>? _authSubscription;
  int _scopeRevision = 0;

  @protected
  String get currentUserId => currentUserIdOrLocal();

  @protected
  Stream<String> get authUserChanges {
    try {
      return Supabase.instance.client.auth.onAuthStateChange.map(
        (authState) => authState.session?.user.id ?? localUserId,
      );
    } catch (_) {
      return const Stream<String>.empty();
    }
  }

  @override
  CaptureDraftState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    _activeUserId = currentUserId;
    final migratedStates = _migrateLegacySnapshot(prefs);
    _authSubscription = authUserChanges.listen(_activateUser);
    ref.onDispose(() => _authSubscription?.cancel());
    return migratedStates[_activeUserId] ??
        _readUserSnapshot(prefs, _activeUserId);
  }

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  bool setDrafts(
    List<Task> drafts, {
    String? sourceText,
    String? aiRawResponse,
    String? userId,
  }) {
    final ownerId = userId ?? _activeUserId;
    final snapshot = CaptureDraftState(
      drafts: drafts
          .where((task) => task.userId == ownerId)
          .toList(growable: false),
      sourceText: _nonEmptyText(sourceText),
      aiRawResponse: _nonEmptyText(aiRawResponse),
      isProcessing: false,
    );
    _persistForUser(ownerId, snapshot);
    if (ownerId != _activeUserId) return false;
    state = snapshot;
    return true;
  }

  void setProcessing(bool value) {
    state = state.copyWith(isProcessing: value);
  }

  void clearDrafts() {
    state = const CaptureDraftState();
    _prefs.remove(_snapshotKey(_activeUserId));
  }

  void removeDraft(int index) {
    final updated = List<Task>.from(state.drafts)..removeAt(index);
    state = state.copyWith(drafts: updated);
    _persist();
  }

  void removeDraftById(String id) {
    final updated =
        state.drafts.where((task) => task.id != id).toList(growable: false);
    if (updated.length == state.drafts.length) return;
    state = state.copyWith(drafts: updated);
    _persist();
  }

  void updateDraft(int index, Task task) {
    if (index < 0 || index >= state.drafts.length) return;
    if (state.drafts[index].userId != _activeUserId ||
        task.userId != _activeUserId) {
      return;
    }
    final updated = List<Task>.from(state.drafts);
    updated[index] = task;
    state = state.copyWith(drafts: updated);
    _persist();
  }

  void _persist() {
    _persistForUser(_activeUserId, state);
  }

  void _persistForUser(String userId, CaptureDraftState snapshot) {
    AppLog.fireAndReport(
      _prefs
          .setString(
            _snapshotKey(userId),
            jsonEncode(_snapshotToJson(userId, snapshot)),
          )
          .then<void>((_) {}),
      module: 'capture',
      operation: 'persist account-scoped drafts failed',
    );
  }

  void _activateUser(String userId) {
    if (userId == _activeUserId) return;
    _activeUserId = userId;
    final revision = ++_scopeRevision;
    state = const CaptureDraftState();
    _migrationFuture.then<void>(
      (_) {
        if (revision != _scopeRevision || _activeUserId != userId) return;
        state = _readUserSnapshot(_prefs, userId);
      },
      onError: (Object _, StackTrace __) {},
    );
  }

  Map<String, CaptureDraftState> _migrateLegacySnapshot(
    SharedPreferences prefs,
  ) {
    final legacyKeys = [
      _legacyCaptureDraftsKey,
      _legacyCaptureSourceTextKey,
      _legacyCaptureProcessingKey,
      _legacyCaptureAiRawResponseKey,
    ];
    if (!legacyKeys.any(prefs.containsKey)) {
      _migrationFuture = Future<void>.value();
      return const {};
    }

    final legacyDrafts = _readDrafts(prefs.getString(_legacyCaptureDraftsKey));
    final groupedDrafts = <String, List<Task>>{};
    for (final task in legacyDrafts) {
      groupedDrafts.putIfAbsent(task.userId, () => []).add(task);
    }
    final legacyOwners = groupedDrafts.keys.toList(growable: false);
    final legacySourceText = prefs.getString(_legacyCaptureSourceTextKey);
    final legacyAiRawResponse = prefs.getString(_legacyCaptureAiRawResponseKey);
    final states = <String, CaptureDraftState>{};
    final writes = <Future<bool>>[];

    for (final entry in groupedDrafts.entries) {
      final userId = entry.key;
      final existing = _readUserSnapshot(prefs, userId);
      if (prefs.containsKey(_snapshotKey(userId))) {
        states[userId] = existing;
        continue;
      }
      final state = CaptureDraftState(
        drafts: entry.value,
        sourceText:
            legacyOwners.length == 1 ? _nonEmptyText(legacySourceText) : null,
        aiRawResponse: legacyOwners.length == 1
            ? _nonEmptyText(legacyAiRawResponse)
            : null,
      );
      states[userId] = state;
      writes.add(
        prefs.setString(
          _snapshotKey(userId),
          jsonEncode(_snapshotToJson(userId, state)),
        ),
      );
    }

    _migrationFuture = Future.wait(writes).then<void>((results) async {
      if (results.any((saved) => !saved)) {
        throw StateError('Could not persist migrated capture drafts');
      }
      await Future.wait(legacyKeys.map(prefs.remove));
    });
    AppLog.fireAndReport(
      _migrationFuture,
      module: 'capture',
      operation: 'migrate account-scoped drafts failed',
    );
    return states;
  }

  CaptureDraftState _readUserSnapshot(
    SharedPreferences prefs,
    String userId,
  ) {
    final raw = prefs.getString(_snapshotKey(userId));
    if (raw == null || raw.trim().isEmpty) return const CaptureDraftState();
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map || decoded['userId'] != userId) {
        return const CaptureDraftState();
      }
      final rawDrafts = decoded['drafts'];
      final drafts = rawDrafts is List
          ? rawDrafts
              .whereType<Map>()
              .map((item) => _taskFromJson(Map<String, dynamic>.from(item)))
              .where((task) => task.userId == userId)
              .toList(growable: false)
          : const <Task>[];
      return CaptureDraftState(
        drafts: drafts,
        sourceText: _nonEmptyText(decoded['sourceText'] as String?),
        aiRawResponse: _nonEmptyText(decoded['aiRawResponse'] as String?),
      );
    } catch (_) {
      return const CaptureDraftState();
    }
  }

  List<Task> _readDrafts(String? raw) {
    if (raw == null || raw.trim().isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((item) => _taskFromJson(Map<String, dynamic>.from(item)))
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  Map<String, dynamic> _snapshotToJson(
    String userId,
    CaptureDraftState snapshot,
  ) =>
      {
        'userId': userId,
        'drafts': snapshot.drafts.map(_taskToJson).toList(growable: false),
        'sourceText': snapshot.sourceText,
        'aiRawResponse': snapshot.aiRawResponse,
      };

  String _snapshotKey(String userId) =>
      '$_captureSnapshotKeyPrefix${base64Url.encode(utf8.encode(userId))}';

  String? _nonEmptyText(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  Map<String, dynamic> _taskToJson(Task task) {
    return {
      'id': task.id,
      'userId': task.userId,
      'title': task.title,
      'dueAt': task.dueAt.toIso8601String(),
      'courseId': task.courseId,
      'courseName': task.courseName,
      'isImportant': task.isImportant,
      'isCompleted': task.isCompleted,
      'status': task.status.name,
      'completedAt': task.completedAt?.toIso8601String(),
      'note': task.note,
      'sourceId': task.sourceId,
      'sourceText': task.sourceText,
      'sharedTaskId': task.sharedTaskId,
      'spaceId': task.spaceId,
      'deletedAt': task.deletedAt?.toIso8601String(),
      'createdAt': task.createdAt.toIso8601String(),
      'updatedAt': task.updatedAt.toIso8601String(),
    };
  }

  Task _taskFromJson(Map<String, dynamic> json) {
    final statusName = json['status'] as String? ?? TaskStatus.pending.name;
    final status = TaskStatus.values.firstWhere(
      (value) => value.name == statusName,
      orElse: () => TaskStatus.pending,
    );

    return Task(
      id: json['id'] as String? ?? '',
      userId: json['userId'] as String? ?? 'local_user',
      title: json['title'] as String? ?? '',
      dueAt:
          DateTime.tryParse(json['dueAt'] as String? ?? '') ?? DateTime.now(),
      courseId: json['courseId'] as String?,
      courseName: json['courseName'] as String? ?? '',
      isImportant: json['isImportant'] as bool? ?? false,
      isCompleted: json['isCompleted'] as bool? ?? false,
      status: status,
      completedAt: json['completedAt'] != null
          ? DateTime.tryParse(json['completedAt'] as String)
          : null,
      note: json['note'] as String?,
      sourceId: json['sourceId'] as String?,
      sourceText: json['sourceText'] as String?,
      sharedTaskId: json['sharedTaskId'] as String?,
      spaceId: json['spaceId'] as String?,
      deletedAt: json['deletedAt'] != null
          ? DateTime.tryParse(json['deletedAt'] as String)
          : null,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
