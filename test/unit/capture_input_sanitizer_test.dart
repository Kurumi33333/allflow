import 'package:allflow/features/capture/presentation/services/capture_input_sanitizer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
      'sanitizeCaptureInput removes paste control characters but keeps newline',
      () {
    final cleaned = sanitizeCaptureInput(
      '\u0016各位同学注意一下\n明天早上8:10前交作业\uFFFC\uFFFD',
    );

    expect(cleaned, '各位同学注意一下\n明天早上8:10前交作业');
  });
}
