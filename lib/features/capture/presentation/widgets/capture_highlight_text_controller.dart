import 'package:allflow/features/capture/presentation/services/capture_time_rule_parser.dart';
import 'package:flutter/material.dart';

class CaptureHighlightTextController extends TextEditingController {
  List<CaptureMatchedSpan> _matchedSpans = const [];
  double _highlightOpacity = 1;

  bool updateMatchedSpans(List<CaptureMatchedSpan> spans) {
    if (_hasActiveComposingRange()) return false;
    final normalized = _normalize(spans);
    if (_isSame(normalized, _matchedSpans)) return false;
    _matchedSpans = normalized;
    notifyListeners();
    return true;
  }

  void setHighlightOpacity(double opacity) {
    if (_hasActiveComposingRange()) return;
    final next = opacity.clamp(0, 1).toDouble();
    if ((next - _highlightOpacity).abs() < 0.001) return;
    _highlightOpacity = next;
    if (_matchedSpans.isNotEmpty) {
      notifyListeners();
    }
  }

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    if (text.isEmpty ||
        _matchedSpans.isEmpty ||
        (withComposing && _hasActiveComposingRange())) {
      return super.buildTextSpan(
        context: context,
        style: style,
        withComposing: withComposing,
      );
    }

    final colorScheme = Theme.of(context).colorScheme;
    final normalStyle = style ?? const TextStyle();
    final baseTextColor = normalStyle.color ?? colorScheme.onSurface;
    final highlightTextColor =
        Color.lerp(baseTextColor, colorScheme.primary, _highlightOpacity) ??
            colorScheme.primary;
    final highlightStyle = normalStyle.copyWith(
      color: highlightTextColor,
      backgroundColor: colorScheme.primary.withValues(
        alpha: 0.12 * _highlightOpacity,
      ),
      fontWeight:
          _highlightOpacity >= 0.85 ? FontWeight.w600 : normalStyle.fontWeight,
    );

    final spans = <InlineSpan>[];
    var cursor = 0;
    for (final matched in _matchedSpans) {
      final start = matched.start.clamp(0, text.length).toInt();
      final end = matched.end.clamp(0, text.length).toInt();
      if (end <= start) continue;

      if (start > cursor) {
        spans.add(
            TextSpan(text: text.substring(cursor, start), style: normalStyle));
      }
      spans.add(
          TextSpan(text: text.substring(start, end), style: highlightStyle));
      cursor = end;
    }
    if (cursor < text.length) {
      spans.add(TextSpan(text: text.substring(cursor), style: normalStyle));
    }

    return TextSpan(style: normalStyle, children: spans);
  }

  bool _hasActiveComposingRange() {
    final composing = value.composing;
    return composing.isValid &&
        !composing.isCollapsed &&
        composing.end <= text.length;
  }

  List<CaptureMatchedSpan> _normalize(List<CaptureMatchedSpan> spans) {
    final valid = spans
        .where((s) => s.start >= 0 && s.end > s.start && s.end <= text.length)
        .toList()
      ..sort((a, b) {
        if (a.start != b.start) return a.start.compareTo(b.start);
        return b.end.compareTo(a.end);
      });

    if (valid.isEmpty) return const [];
    final merged = <CaptureMatchedSpan>[];
    var current = valid.first;

    for (var i = 1; i < valid.length; i++) {
      final next = valid[i];
      if (next.start <= current.end) {
        current = CaptureMatchedSpan(
          start: current.start,
          end: next.end > current.end ? next.end : current.end,
          text: text.substring(
            current.start,
            (next.end > current.end ? next.end : current.end)
                .clamp(0, text.length)
                .toInt(),
          ),
          type: current.type,
        );
      } else {
        merged.add(
          CaptureMatchedSpan(
            start: current.start,
            end: current.end,
            text: text.substring(current.start, current.end),
            type: current.type,
          ),
        );
        current = next;
      }
    }
    merged.add(
      CaptureMatchedSpan(
        start: current.start,
        end: current.end,
        text: text.substring(current.start, current.end),
        type: current.type,
      ),
    );
    return merged;
  }

  bool _isSame(List<CaptureMatchedSpan> a, List<CaptureMatchedSpan> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].start != b[i].start ||
          a[i].end != b[i].end ||
          a[i].type != b[i].type) {
        return false;
      }
    }
    return true;
  }
}
