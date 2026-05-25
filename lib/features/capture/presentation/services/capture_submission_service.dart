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

  final CaptureTimeRuleParser _parser;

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
