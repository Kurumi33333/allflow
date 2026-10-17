import 'package:allflow/features/capture/presentation/services/capture_submission_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const service = CaptureSubmissionService();

  group('prefersAiReview', () {
    test('keeps short single-line input on the rule path', () {
      expect(service.prefersAiReview('买牛奶'), isFalse);
      expect(service.prefersAiReview('明天下午3点交实验报告'), isFalse);
      expect(service.prefersAiReview('  买牛奶\n  '), isFalse);
    });

    test('sends multi-line notices to AI review', () {
      expect(
        service.prefersAiReview('各位同学：\n周五前交实验报告\n周日前交读书笔记'),
        isTrue,
      );
    });

    test('sends long single-line text to AI review', () {
      expect(
        service.prefersAiReview(
            '通' * (CaptureSubmissionService.aiReviewMinLength + 1)),
        isTrue,
      );
      expect(
        service
            .prefersAiReview('通' * CaptureSubmissionService.aiReviewMinLength),
        isFalse,
      );
    });
  });
}
