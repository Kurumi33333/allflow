import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('task time formatter uses period-aware name', () {
    final formatter =
        File('lib/core/formatters/date_formatters.dart').readAsStringSync();
    final reviewDraftCard =
        File('lib/features/tasks/presentation/widgets/review_draft_card.dart')
            .readAsStringSync();

    expect(formatter, contains('formatPeriodTime'));
    expect(formatter, isNot(contains('formatTimeOnly')));
    expect(reviewDraftCard, contains('formatPeriodTime'));
    expect(reviewDraftCard, isNot(contains('formatTimeOnly')));
  });

  test('review draft card uses shared pressable components', () {
    final source =
        File('lib/features/tasks/presentation/widgets/review_draft_card.dart')
            .readAsStringSync();

    expect(source, contains('AppIconButton'));
    expect(source, contains('AppPressableSurface'));
    expect(source, isNot(contains('GestureDetector')));
    expect(source, isNot(contains('AppPressMotion')));
  });

  test('reminder picker uses shared stable bottom action sheet', () {
    final source = File(
      'lib/features/tasks/presentation/widgets/edit_task_reminder_picker.dart',
    ).readAsStringSync();

    expect(source, contains('AppBottomActionSheet'));
    expect(
      File('lib/shared/widgets/app_bottom_action_sheet.dart').existsSync(),
      isTrue,
    );
  });

  test('speech initialization failure is cached and guarded', () {
    final service =
        File('lib/services/speech/speech_service.dart').readAsStringSync();

    expect(service, contains('_initializationFailed'));
    expect(service, contains('on PlatformException'));
    expect(service, contains('on MissingPluginException'));
  });
}
