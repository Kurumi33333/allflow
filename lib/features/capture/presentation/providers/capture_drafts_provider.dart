import 'dart:convert';

import 'package:allflow/core/providers/shared_preferences_provider.dart';
import 'package:allflow/models/task.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _captureDraftsKey = 'capture.drafts';
const _captureSourceTextKey = 'capture.source_text';
const _captureProcessingKey = 'capture.processing';

class CaptureDraftState {
  const CaptureDraftState({
    this.drafts = const [],
    this.isProcessing = false,
    this.sourceText,
  });

  final List<Task> drafts;
  final bool isProcessing;
  final String? sourceText;

  CaptureDraftState copyWith({
    List<Task>? drafts,
    bool? isProcessing,
    String? sourceText,
  }) {
    return CaptureDraftState(
      drafts: drafts ?? this.drafts,
      isProcessing: isProcessing ?? this.isProcessing,
      sourceText: sourceText ?? this.sourceText,
    );
  }
}

final captureDraftsProvider =
    NotifierProvider<CaptureDraftsNotifier, CaptureDraftState>(
  CaptureDraftsNotifier.new,
);

class CaptureDraftsNotifier extends Notifier<CaptureDraftState> {
  @override
  CaptureDraftState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return CaptureDraftState(
      drafts: _readDrafts(prefs),
      isProcessing: prefs.getBool(_captureProcessingKey) ?? false,
      sourceText: prefs.getString(_captureSourceTextKey),
    );
  }

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  void setDrafts(List<Task> drafts, {String? sourceText}) {
    state = state.copyWith(
      drafts: drafts,
      sourceText: sourceText,
      isProcessing: false,
    );
    _persist();
  }

  void setProcessing(bool value) {
    state = state.copyWith(isProcessing: value);
    _prefs.setBool(_captureProcessingKey, value);
  }

  void clearDrafts() {
    state = const CaptureDraftState();
    _prefs.remove(_captureDraftsKey);
    _prefs.remove(_captureSourceTextKey);
    _prefs.remove(_captureProcessingKey);
  }

  void removeDraft(int index) {
    final updated = List<Task>.from(state.drafts)..removeAt(index);
    state = state.copyWith(drafts: updated);
    _persist();
  }

  void updateDraft(int index, Task task) {
    if (index < 0 || index >= state.drafts.length) return;
    final updated = List<Task>.from(state.drafts);
    updated[index] = task;
    state = state.copyWith(drafts: updated);
    _persist();
  }

  void _persist() {
    _prefs.setString(
      _captureDraftsKey,
      jsonEncode(state.drafts.map(_taskToJson).toList()),
    );
    if (state.sourceText == null || state.sourceText!.trim().isEmpty) {
      _prefs.remove(_captureSourceTextKey);
    } else {
      _prefs.setString(_captureSourceTextKey, state.sourceText!.trim());
    }
    _prefs.setBool(_captureProcessingKey, state.isProcessing);
  }

  List<Task> _readDrafts(SharedPreferences prefs) {
    final raw = prefs.getString(_captureDraftsKey);
    if (raw == null || raw.trim().isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((item) => _taskFromJson(Map<String, dynamic>.from(item)))
          .toList();
    } catch (_) {
      return const [];
    }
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
      dueAt: DateTime.tryParse(json['dueAt'] as String? ?? '') ?? DateTime.now(),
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
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
