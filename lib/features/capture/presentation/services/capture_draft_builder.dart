import 'package:allflow/features/capture/presentation/services/capture_time_rule_parser.dart';
import 'package:allflow/features/tasks/domain/task_category.dart';
import 'package:allflow/features/tasks/domain/task_category_presets.dart';
import 'package:allflow/features/tasks/domain/task_category_rule_matcher.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/services/ai/ai_draft_parser.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

class CaptureDraftBuilder {
  const CaptureDraftBuilder();

  static const _trustedDueAtConfidence = 0.8;
  static const _timeRuleParser = CaptureTimeRuleParser();
  static const _categoryRuleMatcher = TaskCategoryRuleMatcher();
  static const _uuid = Uuid();

  List<Task> buildFromAiResult(
    AiParseResult result, {
    required String originalText,
    required String userId,
    bool saveSourceText = true,
    DateTime? dueAtOverride,
    DateTime? defaultDueAt,
    DateTime? now,
  }) {
    final reference = now ?? DateTime.now();
    final fallbackDueAt = defaultDueAt ?? _fallbackDueAt(reference);
    final dueHints = _buildDueHintsFromText(originalText, now: reference);

    return result.tasks
        .asMap()
        .entries
        .map((entry) {
          final index = entry.key;
          final draft = entry.value;
          final title = draft.title.trim();
          if (title.isEmpty) return null;
          final hintedDueAt = _shouldKeepAiDueAt(draft)
              ? null
              : _matchHintedDueAt(
                  draft: draft,
                  taskIndex: index,
                  hints: dueHints,
                );
          final resolvedDueAt = dueAtOverride ??
              _resolveDueAt(
                draft: draft,
                originalText: originalText,
                fallbackDueAt: fallbackDueAt,
                hintedDueAt: hintedDueAt,
              );
          final category = _resolveCategory(
            draft: draft,
            title: title,
            originalText: originalText,
          );
          return Task(
            id: _uuid.v4(),
            userId: userId,
            title: title,
            dueAt: resolvedDueAt,
            courseName: category.name,
            isImportant: draft.isImportant,
            status: TaskStatus.pending,
            note: _mergeNote(draft.note, result.sourceSummary),
            sourceText: saveSourceText ? originalText : null,
          );
        })
        .whereType<Task>()
        .toList();
  }

  List<Task> buildFromText({
    required String text,
    required String userId,
    bool saveSourceText = true,
    DateTime? dueAtOverride,
    DateTime? defaultDueAt,
  }) {
    final lines = text
        .split(RegExp(r'\r?\n'))
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    if (lines.isEmpty) return const [];
    return lines.map((line) {
      final now = DateTime.now();
      return Task(
        id: _uuid.v4(),
        userId: userId,
        title: line,
        dueAt: dueAtOverride ??
            defaultDueAt ??
            DateTime(now.year, now.month, now.day + 1),
        courseName: TaskCategoryPresets.fallback.name,
        isImportant: false,
        status: TaskStatus.pending,
        sourceText: saveSourceText ? text : null,
      );
    }).toList();
  }

  DateTime _fallbackDueAt(DateTime now) {
    return DateTime(now.year, now.month, now.day + 1, 18, 0);
  }

  bool _shouldKeepAiDueAt(TaskDraft draft) {
    return draft.dueAt != null &&
        draft.confidence.dueAt >= _trustedDueAtConfidence;
  }

  TaskCategory _resolveCategory({
    required TaskDraft draft,
    required String title,
    required String originalText,
  }) {
    final aiCategory = TaskCategoryPresets.resolveAiCategory(
      categoryKey: draft.categoryKey,
      categoryName: draft.courseName,
      legacyCourseName: draft.courseName,
      confidence: draft.confidence.courseName,
    );
    if (aiCategory.key != TaskCategoryPresets.fallbackKey) {
      return aiCategory;
    }
    return _categoryRuleMatcher.matchText(
          title: title,
          note: draft.note,
          sourceText: originalText,
        ) ??
        aiCategory;
  }

  DateTime _resolveDueAt({
    required TaskDraft draft,
    required String originalText,
    required DateTime fallbackDueAt,
    DateTime? hintedDueAt,
  }) {
    if (hintedDueAt != null) return hintedDueAt;

    final parsed = draft.dueAt;
    if (parsed == null) {
      final dueAtFromNote = _resolveDueAtFromNote(draft.note);
      return dueAtFromNote ?? fallbackDueAt;
    }

    if (_isDateOnlyIso(draft.dueAtRaw)) {
      return DateTime(parsed.year, parsed.month, parsed.day, 23, 59);
    }

    if (parsed.hour == 0 && parsed.minute == 0) {
      final extracted = extractTimeFromText(originalText);
      if (extracted != null) {
        return DateTime(
          parsed.year,
          parsed.month,
          parsed.day,
          extracted.hour,
          extracted.minute,
        );
      }
    }
    return parsed;
  }

  DateTime? _resolveDueAtFromNote(String? note) {
    final content = note?.trim();
    if (content == null || content.isEmpty) return null;
    return _timeRuleParser.parse(content).dueAt;
  }

  List<_DueHint> _buildDueHintsFromText(String text, {DateTime? now}) {
    final segments = _splitIntoHintSegments(text);
    if (segments.isEmpty) return const [];

    return segments
        .map((segment) {
          final parsed = _timeRuleParser.parse(segment, now: now);
          if (parsed.dueAt == null) return null;
          return _DueHint(segment: segment, dueAt: parsed.dueAt!);
        })
        .whereType<_DueHint>()
        .toList(growable: false);
  }

  List<String> _splitIntoHintSegments(String text) {
    final primarySegments = text
        .split(RegExp(r'\r?\n|然后|并且|接着|之后|随后|;|；|。|，|,'))
        .map((segment) => segment.trim())
        .where((segment) => segment.isNotEmpty)
        .toList(growable: false);
    if (primarySegments.isEmpty) return const [];

    final segments = <String>[];
    for (final segment in primarySegments) {
      segments.addAll(_splitByDateAnchors(segment));
    }
    return segments;
  }

  List<String> _splitByDateAnchors(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return const [];

    final anchorPattern = RegExp(
      r'(今天|明天|后天|大后天|今晚|明晚|(?:(?:本|这|这个|下)周|周)[一二三四五六日天]|\d{4}[-/.]\d{1,2}[-/.]\d{1,2}|\d{1,2}月\d{1,2}日?)',
    );
    final matches = anchorPattern.allMatches(trimmed).toList(growable: false);
    if (matches.length <= 1) return [trimmed];

    final parts = <String>[];
    for (var i = 0; i < matches.length; i++) {
      final start = matches[i].start;
      final end =
          i + 1 < matches.length ? matches[i + 1].start : trimmed.length;
      final part = trimmed.substring(start, end).trim();
      if (part.isNotEmpty) parts.add(part);
    }
    return parts.isEmpty ? [trimmed] : parts;
  }

  DateTime? _matchHintedDueAt({
    required TaskDraft draft,
    required int taskIndex,
    required List<_DueHint> hints,
  }) {
    if (hints.isEmpty) return null;

    final title = draft.title.trim();
    if (title.isNotEmpty) {
      for (final hint in hints) {
        if (hint.segment.contains(title)) return hint.dueAt;
      }
    }

    if (taskIndex >= 0 && taskIndex < hints.length) {
      return hints[taskIndex].dueAt;
    }
    return hints.last.dueAt;
  }

  bool _isDateOnlyIso(String? input) {
    if (input == null) return false;
    return RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(input.trim());
  }

  TimeOfDay? extractTimeFromText(String text) {
    final normalized = text.replaceAll('：', ':');

    final hhmm = RegExp(r'(\d{1,2})\s*:\s*(\d{2})').firstMatch(normalized);
    if (hhmm != null) {
      final h = int.tryParse(hhmm.group(1)!);
      final m = int.tryParse(hhmm.group(2)!);
      if (h != null && m != null) {
        return TimeOfDay(
          hour: CaptureTimeRuleParser.to24Hour(h, normalized),
          minute: m.clamp(0, 59).toInt(),
        );
      }
    }

    final halfMatch = RegExp(r'(\d{1,2})\s*点半').firstMatch(normalized);
    if (halfMatch != null) {
      final h = int.tryParse(halfMatch.group(1)!);
      if (h != null) {
        return TimeOfDay(
            hour: CaptureTimeRuleParser.to24Hour(h, normalized), minute: 30);
      }
    }

    final dotMinute =
        RegExp(r'(\d{1,2})\s*点\s*(\d{1,2})\s*分?').firstMatch(normalized);
    if (dotMinute != null) {
      final h = int.tryParse(dotMinute.group(1)!);
      final m = int.tryParse(dotMinute.group(2)!);
      if (h != null && m != null) {
        return TimeOfDay(
          hour: CaptureTimeRuleParser.to24Hour(h, normalized),
          minute: m.clamp(0, 59).toInt(),
        );
      }
    }

    final dotOnly = RegExp(r'(\d{1,2})\s*点').firstMatch(normalized);
    if (dotOnly != null) {
      final h = int.tryParse(dotOnly.group(1)!);
      if (h != null) {
        return TimeOfDay(
            hour: CaptureTimeRuleParser.to24Hour(h, normalized), minute: 0);
      }
    }
    return null;
  }

  String? _mergeNote(String? note, String sourceSummary) {
    final cleanNote = note?.trim() ?? '';
    final cleanSummary = sourceSummary.trim();
    if (cleanSummary.isEmpty) {
      return cleanNote.isEmpty ? null : cleanNote;
    }
    if (cleanNote.isEmpty) return '来源摘要：$cleanSummary';
    return '$cleanNote\n\n来源摘要：$cleanSummary';
  }
}

class _DueHint {
  const _DueHint({required this.segment, required this.dueAt});
  final String segment;
  final DateTime dueAt;
}
