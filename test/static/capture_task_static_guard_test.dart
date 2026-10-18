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

  test('date and time pickers use the shared 24-hour iOS-style sheet', () {
    final helper =
        File('lib/shared/widgets/app_date_time_picker.dart').readAsStringSync();
    expect(helper, contains('CupertinoDatePicker('));
    expect(helper, contains('use24hFormat: true'));
    expect(
      File('lib/shared/widgets/app_time_picker.dart').readAsStringSync(),
      contains('showAppDateTimePicker('),
    );

    final libFiles = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'));
    for (final file in libFiles) {
      final source = file.readAsStringSync();
      expect(source, isNot(contains('showTimePicker(')), reason: file.path);
      expect(source, isNot(contains('showDatePicker(')), reason: file.path);
    }
  });

  test('controls use the iOS switch, spinner, checkbox and feedback capsule',
      () {
    final banned = RegExp(
      r'(?<![\w.])(Switch|Checkbox|CircularProgressIndicator|'
      r'LinearProgressIndicator)(\.adaptive)?\(|SnackBar\(content:',
    );
    final libFiles = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'));
    for (final file in libFiles) {
      expect(
        banned.hasMatch(file.readAsStringSync()),
        isFalse,
        reason: file.path,
      );
    }
  });

  test('speech initialization failure is retryable and permission guarded', () {
    final service =
        File('lib/services/speech/speech_service.dart').readAsStringSync();

    // On-device sherpa-onnx recognition: init failure leaves no cached state
    // so the next start retries, and recording is guarded by mic permission.
    expect(service, contains('_recorder.hasPermission()'));
    expect(service, contains('_initializeFuture = null'));
    expect(service, contains('_recognizer == null && !await initialize()'));
    expect(service, isNot(contains('_initializationFailed')));
    expect(service, contains('local sherpa-onnx initialization failed'));
    expect(service, contains('microphone stream failed to start'));
    expect(service, contains('cancelListening'));
    expect(service, contains('_recorder.stop()'));
    expect(service, isNot(contains('return started')));
  });

  test('main navigation capture uses embedded panel without page route', () {
    final holder = File(
      'lib/features/navigation/presentation/pages/main_navigation_holder.dart',
    ).readAsStringSync();
    final shell = File(
      'lib/features/navigation/presentation/widgets/main_navigation_shell.dart',
    ).readAsStringSync();

    expect(holder, contains('CapturePanel'));
    expect(holder, isNot(contains('CapturePage')));
    expect(holder, isNot(contains('appSecondaryPageRoute')));
    expect(shell, contains('AppModalBottomPanel'));
    expect(shell, isNot(contains('BackdropFilter')));
    expect(shell, isNot(contains('ImageFiltered')));
  });
}
