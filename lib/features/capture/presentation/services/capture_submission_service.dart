import 'package:allflow/features/capture/presentation/services/capture_time_rule_parser.dart';

enum CaptureSubmissionRoute { directCreate, aiReview }

class CaptureSubmissionDecision {
  const CaptureSubmissionDecision({
    required this.route,
    required this.parseResult,
    required this.resolvedTitle,
  });

  final CaptureSubmissionRoute route;
  final CaptureParseResult parseResult;
  final String resolvedTitle;
}

class CaptureSubmissionService {
  const CaptureSubmissionService({CaptureTimeRuleParser? parser})
      : _parser = parser ?? const CaptureTimeRuleParser();

  /// Longer than this a single line is more likely a pasted notice than a task.
  static const int aiReviewMinLength = 80;

  final CaptureTimeRuleParser _parser;

  /// Whether quick-add text should go to AI parsing and draft review instead
  /// of the one-task-per-line rule builder: pasted or shared notices span
  /// several lines or run long, and splitting them by line yields junk tasks.
  bool prefersAiReview(String text) {
    final trimmed = text.trim();
    if (trimmed.length > aiReviewMinLength) return true;
    return trimmed
            .split(RegExp(r'\r?\n'))
            .where((l) => l.trim().isNotEmpty)
            .length >
        1;
  }

  CaptureSubmissionDecision evaluate(
    String text, {
    DateTime? now,
  }) {
    final parseResult = _parser.parse(text, now: now);
    final resolvedTitle = parseResult.cleanedText.isEmpty
        ? text.trim()
        : parseResult.cleanedText.trim();
    final route = parseResult.canDirectCreate
        ? CaptureSubmissionRoute.directCreate
        : CaptureSubmissionRoute.aiReview;
    return CaptureSubmissionDecision(
      route: route,
      parseResult: parseResult,
      resolvedTitle: resolvedTitle,
    );
  }
}
