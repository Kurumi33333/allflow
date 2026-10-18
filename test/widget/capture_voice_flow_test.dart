import 'package:flutter/cupertino.dart'
    show CupertinoDatePicker, CupertinoDatePickerMode;
import 'dart:async';

import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/providers/shared_preferences_provider.dart';
import 'package:allflow/features/capture/presentation/pages/capture_page.dart';
import 'package:allflow/features/capture/presentation/providers/capture_drafts_provider.dart';
import 'package:allflow/features/capture/presentation/services/capture_image_recognition_service.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_blocking_overlay.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_flow.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_round_icon_action.dart';
import 'package:allflow/features/tasks/presentation/pages/edit_task_page.dart';
import 'package:allflow/features/tasks/presentation/pages/review_drafts_page.dart';
import 'package:allflow/services/ai/ai_parsing_service.dart';
import 'package:allflow/services/ai/ai_draft_parser.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/services/speech/speech_service.dart';
import 'package:allflow/shared/widgets/app_motion_blurred_transition.dart';
import 'package:allflow/shared/widgets/app_motion_text_pulse.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  for (final compact in [false, true]) {
    testWidgets(
      'processing overlay supports cancel (compact: $compact)',
      (tester) async {
        final freezeSignal = ValueNotifier<int>(0);
        var cancelCount = 0;
        await tester.pumpWidget(
          _buildTestApp(
            prefs,
            Scaffold(
              body: CaptureBlockingOverlay(
                isDark: false,
                freezeSignal: freezeSignal,
                compact: compact,
                onCancel: () => cancelCount += 1,
              ),
            ),
          ),
        );

        final cancelButton =
            find.byKey(const Key('captureCancelParsingButton'));
        expect(cancelButton, findsOneWidget);
        await tester.tap(cancelButton);
        await tester.pump();
        expect(cancelCount, 1);

        await tester.pumpWidget(const SizedBox.shrink());
        freezeSignal.dispose();
      },
    );
  }

  testWidgets('cancelled task parsing ignores its late response', (
    tester,
  ) async {
    final parseCompleter = Completer<AiParseEnvelope>();
    var parseCount = 0;
    await tester.pumpWidget(
      _buildTestApp(
        prefs,
        Scaffold(
          body: CaptureFlow(
            isActive: false,
            presentation: CaptureFlowPresentation.panel,
            speech: _FakeCaptureSpeechService(),
            aiParseRequest: (_) {
              parseCount += 1;
              return parseCompleter.future;
            },
          ),
        ),
      ),
    );

    await tester.enterText(
      find.byKey(const Key('captureQuickAddTextField')),
      '买牛奶',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('captureQuickAddSubmitButton')));
    await tester.pump();
    await tester.pump();

    expect(parseCount, 1);
    final cancelButton = find.byKey(const Key('captureCancelParsingButton'));
    expect(cancelButton, findsOneWidget);
    await tester.tap(cancelButton);
    await tester.pump();

    expect(find.byKey(const Key('captureCancelParsingButton')), findsNothing);
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('captureQuickAddTextField')))
          .controller
          ?.text,
      '买牛奶',
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byKey(const Key('capture-panel-content'))),
      listen: false,
    );
    expect(container.read(captureDraftsProvider).isProcessing, isFalse);

    parseCompleter.complete(
      AiParseEnvelope(
        result: AiParseResult(
          tasks: [
            TaskDraft(
              title: '迟到的解析结果',
              confidence: DraftConfidence(),
            ),
          ],
          invalidTasks: const [],
          sourceSummary: '',
        ),
        rawResponse: const {},
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(container.read(captureDraftsProvider).drafts, isEmpty);
    expect(container.read(captureDraftsProvider).isProcessing, isFalse);
  });

  testWidgets('voice starts speech service and partial text fills input', (
    tester,
  ) async {
    final speech = _FakeCaptureSpeechService();
    await tester.pumpWidget(_buildTestApp(prefs, CapturePage(speech: speech)));
    await tester.pump();

    await tester.tap(find.byKey(const Key('captureQuickAddVoiceButton')));
    await tester.pump();
    speech.emitPartial('明天下午3点');
    await tester.pump();

    expect(speech.initializeCount, 1);
    expect(speech.startCount, 1);
    expect(find.byTooltip('停止语音输入'), findsOneWidget);
    expect(
      tester
          .widget<TextField>(
            find.byKey(const Key('captureQuickAddTextField')),
          )
          .controller
          ?.text,
      '明天下午3点',
    );
    expect(find.byKey(const Key('captureRecognizedTimeButton')), findsNothing);
    speech.emitStopped();
    await tester.pump();
    expect(
        find.byKey(const Key('captureRecognizedTimeButton')), findsOneWidget);
  });

  testWidgets('recognized time button opens the date picker', (tester) async {
    await tester.pumpWidget(_buildTestApp(prefs, const CapturePage()));

    await tester.enterText(
      find.byKey(const Key('captureQuickAddTextField')),
      '明天下午3点提交数学作业',
    );
    await tester.pump();

    final timeButton = find.byKey(const Key('captureRecognizedTimeButton'));
    expect(timeButton, findsOneWidget);
    await tester.tap(timeButton);
    await tester.pumpAndSettle();

    // One sheet picks both the date and the time.
    expect(find.byType(CupertinoDatePicker), findsOneWidget);
    expect(
      tester.widget<CupertinoDatePicker>(find.byType(CupertinoDatePicker)).mode,
      CupertinoDatePickerMode.dateAndTime,
    );
    Navigator.of(tester.element(find.byType(CupertinoDatePicker))).pop();
    await tester.pumpAndSettle();
  });

  for (final saveSourceText in [false, true]) {
    testWidgets(
      'rule based capture respects save source text setting ($saveSourceText)',
      (tester) async {
        await prefs.setBool('settings.save_source_text', saveSourceText);
        await tester.pumpWidget(_buildTestApp(prefs, const CapturePage()));
        await tester.enterText(
          find.byKey(const Key('captureQuickAddTextField')),
          '三小时后提交数学作业',
        );
        await tester.pump();
        await tester.tap(find.byKey(const Key('captureQuickAddSubmitButton')));
        await tester.pumpAndSettle();

        final editPage = tester.widget<EditTaskPage>(find.byType(EditTaskPage));
        expect(
          editPage.initialDraft?.sourceText,
          saveSourceText ? '三小时后提交数学作业' : isNull,
        );
      },
    );
  }

  testWidgets('pending drafts are reviewed before another AI parse', (
    tester,
  ) async {
    final pendingDraft = Task(
      id: 'existing-draft',
      userId: 'user-1',
      title: '先前识别的任务',
      dueAt: DateTime(2026, 10, 13, 10),
    );
    var parseCallCount = 0;
    await tester.pumpWidget(
      _buildTestApp(
        prefs,
        Scaffold(
          body: CaptureFlow(
            isActive: false,
            presentation: CaptureFlowPresentation.panel,
            speech: _FakeCaptureSpeechService(),
            aiParseRequest: (_) async {
              parseCallCount++;
              return AiParseEnvelope(
                result: AiParseResult(
                  tasks: [
                    TaskDraft(title: '新任务', confidence: DraftConfidence()),
                  ],
                  invalidTasks: const [],
                  sourceSummary: '',
                ),
                rawResponse: const {},
              );
            },
          ),
        ),
        overrides: [
          captureDraftsProvider.overrideWith(
            () => _SeededCaptureDraftsNotifier([pendingDraft]),
          ),
        ],
      ),
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(CaptureFlow)),
      listen: false,
    );
    expect(
      container.read(captureDraftsProvider).drafts.single.id,
      pendingDraft.id,
    );

    await tester.enterText(
      find.byKey(const Key('captureQuickAddTextField')),
      '整理课堂笔记',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('captureQuickAddSubmitButton')));
    await tester.pumpAndSettle();

    expect(find.byType(ReviewDraftsPage), findsOneWidget);
    expect(find.text('先前识别的任务'), findsOneWidget);
    expect(parseCallCount, 0);
    expect(
      container.read(captureDraftsProvider).drafts.single.id,
      pendingDraft.id,
    );

    Navigator.of(tester.element(find.byType(ReviewDraftsPage))).pop();
    await tester.pumpAndSettle();

    expect(
      find.text('还有识别草稿未处理，请先确认或删除后再继续解析。'),
      findsOneWidget,
    );
    expect(
      tester
          .widget<TextField>(
            find.byKey(const Key('captureQuickAddTextField')),
          )
          .controller
          ?.text,
      '整理课堂笔记',
    );
    expect(parseCallCount, 0);
    expect(
      container.read(captureDraftsProvider).drafts.single.id,
      pendingDraft.id,
    );
  });

  for (final saveSourceText in [false, true]) {
    testWidgets(
      'AI capture respects save source text setting ($saveSourceText)',
      (tester) async {
        await prefs.setBool('settings.save_source_text', saveSourceText);
        final result = AiParseResult(
          tasks: [
            TaskDraft(
              title: '买牛奶',
              confidence: DraftConfidence(),
            ),
          ],
          invalidTasks: const [],
          sourceSummary: '',
        );
        await tester.pumpWidget(
          _buildTestApp(
            prefs,
            Scaffold(
              body: CaptureFlow(
                isActive: false,
                presentation: CaptureFlowPresentation.panel,
                speech: _FakeCaptureSpeechService(),
                aiParseRequest: (_) async =>
                    AiParseEnvelope(result: result, rawResponse: const {}),
              ),
            ),
          ),
        );
        final container = ProviderScope.containerOf(
          tester.element(find.byType(CaptureFlow)),
          listen: false,
        );
        await tester.enterText(
          find.byKey(const Key('captureQuickAddTextField')),
          '买牛奶',
        );
        await tester.pump();
        await tester.tap(find.byKey(const Key('captureQuickAddSubmitButton')));
        await tester.pumpAndSettle();

        expect(
          container.read(captureDraftsProvider).drafts.single.sourceText,
          saveSourceText ? '买牛奶' : isNull,
        );
      },
    );
  }

  testWidgets('AI fallback respects disabled save source text setting', (
    tester,
  ) async {
    await prefs.setBool('settings.save_source_text', false);
    await tester.pumpWidget(
      _buildTestApp(
        prefs,
        Scaffold(
          body: CaptureFlow(
            isActive: false,
            presentation: CaptureFlowPresentation.panel,
            speech: _FakeCaptureSpeechService(),
            aiParseRequest: (_) async => AiParseEnvelope(
              result: AiParseResult(
                tasks: const [],
                invalidTasks: const [],
                sourceSummary: '',
              ),
              rawResponse: const {},
            ),
          ),
        ),
      ),
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(CaptureFlow)),
      listen: false,
    );
    await tester.enterText(
      find.byKey(const Key('captureQuickAddTextField')),
      '买牛奶',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('captureQuickAddSubmitButton')));
    await tester.pumpAndSettle();

    expect(
        container.read(captureDraftsProvider).drafts.single.sourceText, isNull);
  });

  testWidgets('voice shows starting then listening state beside the input', (
    tester,
  ) async {
    final startCompleter = Completer<bool>();
    final speech = _FakeCaptureSpeechService(
      startCompleter: startCompleter,
    );
    await tester.pumpWidget(_buildTestApp(prefs, CapturePage(speech: speech)));
    await tester.pump();

    await tester.tap(find.byKey(const Key('captureQuickAddVoiceButton')));
    await tester.pump();

    expect(find.byTooltip('取消启动'), findsOneWidget);
    expect(
      tester
          .widget<CaptureRoundIconAction>(
            find.byKey(const Key('captureQuickAddVoiceButton')),
          )
          .selected,
      isTrue,
    );
    final startingButton = tester.widget<CaptureRoundIconAction>(
      find.byKey(const Key('captureQuickAddVoiceButton')),
    );
    expect(startingButton.iconWidget, isNotNull);
    expect(find.byTooltip('取消启动'), findsOneWidget);

    startCompleter.complete(true);
    await tester.pump();

    expect(find.byTooltip('停止语音输入'), findsOneWidget);
    final listeningButton = tester.widget<CaptureRoundIconAction>(
      find.byKey(const Key('captureQuickAddVoiceButton')),
    );
    expect(listeningButton.icon, AppIcons.stop_circle);
    expect(find.byTooltip('停止语音输入'), findsOneWidget);
  });

  testWidgets('tap while voice start is pending cancels late start', (
    tester,
  ) async {
    final startCompleter = Completer<bool>();
    final speech = _FakeCaptureSpeechService(
      startCompleter: startCompleter,
    );
    await tester.pumpWidget(_buildTestApp(prefs, CapturePage(speech: speech)));
    await tester.pump();

    await tester.tap(find.byKey(const Key('captureQuickAddVoiceButton')));
    await tester.pump();
    expect(find.byTooltip('取消启动'), findsOneWidget);

    await tester.tap(find.byKey(const Key('captureQuickAddVoiceButton')));
    await tester.pump();

    expect(speech.stopCount, 1);
    expect(speech.cancelCount, 1);

    startCompleter.complete(true);
    await tester.pump();
    await tester.pump();

    expect(speech.stopCount, 2);
    expect(speech.cancelCount, 2);
    expect(find.byTooltip('取消启动'), findsNothing);
    expect(find.byTooltip('停止语音输入'), findsNothing);
  });

  testWidgets('deactivating capture cancels a pending voice start', (
    tester,
  ) async {
    final startCompleter = Completer<bool>();
    final speech = _FakeCaptureSpeechService(
      startCompleter: startCompleter,
    );
    var active = true;
    await tester.pumpWidget(
      _buildTestApp(
        prefs,
        StatefulBuilder(
          builder: (context, setState) => Scaffold(
            body: Stack(
              children: [
                CaptureFlow(
                  isActive: active,
                  presentation: CaptureFlowPresentation.panel,
                  speech: speech,
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  child: TextButton(
                    key: const Key('deactivate-capture'),
                    onPressed: () => setState(() => active = false),
                    child: const Text('hide panel'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.byKey(const Key('captureQuickAddVoiceButton')));
    await tester.pump();
    expect(speech.startCount, 1);

    await tester.tap(find.byKey(const Key('deactivate-capture')));
    await tester.pump();

    startCompleter.complete(true);
    await tester.pump();
    await tester.pump();

    expect(speech.isListening, isFalse);
    expect(speech.stopCount, 2);
    expect(speech.cancelCount, 2);
    expect(find.byTooltip('停止语音输入'), findsNothing);
    speech.emitPartial('不应写入的内容');
    await tester.pump();
    expect(
      tester
          .widget<TextField>(
            find.byKey(const Key('captureQuickAddTextField')),
          )
          .controller
          ?.text,
      isEmpty,
    );
  });

  testWidgets('backgrounding stops an active speech session', (tester) async {
    final speech = _FakeCaptureSpeechService();
    await tester.pumpWidget(_buildTestApp(prefs, CapturePage(speech: speech)));
    await tester.pump();

    await tester.tap(find.byKey(const Key('captureQuickAddVoiceButton')));
    await tester.pump();
    expect(speech.isListening, isTrue);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();

    expect(speech.isListening, isFalse);
    expect(speech.stopCount, 1);
    expect(speech.cancelCount, 1);
    expect(find.byTooltip('停止语音输入'), findsNothing);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  });

  testWidgets('backgrounding cancels a pending speech start', (tester) async {
    final startCompleter = Completer<bool>();
    final speech = _FakeCaptureSpeechService(
      startCompleter: startCompleter,
    );
    await tester.pumpWidget(_buildTestApp(prefs, CapturePage(speech: speech)));
    await tester.pump();

    await tester.tap(find.byKey(const Key('captureQuickAddVoiceButton')));
    await tester.pump();
    expect(speech.startCount, 1);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await tester.pump();
    startCompleter.complete(true);
    await tester.pump();
    await tester.pump();

    expect(speech.isListening, isFalse);
    expect(speech.stopCount, 2);
    expect(speech.cancelCount, 2);
    expect(find.byTooltip('停止语音输入'), findsNothing);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  });

  testWidgets('hiding capture during speech initialization prevents start', (
    tester,
  ) async {
    final initializeCompleter = Completer<bool>();
    final speech = _FakeCaptureSpeechService(
      initializeCompleter: initializeCompleter,
    );
    await tester.pumpWidget(_buildTestApp(prefs, CapturePage(speech: speech)));
    await tester.pump();

    await tester.tap(find.byKey(const Key('captureQuickAddVoiceButton')));
    await tester.pump();
    expect(speech.startCount, 0);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(speech.stopCount, 0);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await tester.pump();

    initializeCompleter.complete(true);
    await tester.pump();
    await tester.pump();

    expect(speech.startCount, 0);
    expect(speech.isListening, isFalse);
    expect(find.byTooltip('取消启动'), findsNothing);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  });

  testWidgets('speech status and error callbacks clear listening state', (
    tester,
  ) async {
    final speech = _FakeCaptureSpeechService();
    await tester.pumpWidget(_buildTestApp(prefs, CapturePage(speech: speech)));
    await tester.pump();

    await tester.tap(find.byKey(const Key('captureQuickAddVoiceButton')));
    await tester.pump();
    expect(find.byTooltip('停止语音输入'), findsOneWidget);

    speech.emitStopped();
    await tester.pump();
    expect(find.byTooltip('停止语音输入'), findsNothing);
    expect(
      find.text('本地语音识别中断，请再试一次。'),
      findsNothing,
    );
    speech.emitError('error_permission');
    await tester.pump();
    expect(
      find.text('本地语音识别中断，请再试一次。'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('captureQuickAddVoiceButton')));
    await tester.pump();
    speech.emitError('error_speech_timeout');
    await tester.pump();

    expect(find.text('没有听到语音，请再试一次'), findsOneWidget);
    expect(
      find.text('本地语音识别中断，请再试一次。'),
      findsNothing,
    );
    expect(
      tester
          .widget<CaptureRoundIconAction>(
            find.byKey(const Key('captureQuickAddVoiceButton')),
          )
          .selected,
      isFalse,
    );
  });

  testWidgets('final voice result fills input without auto submitting', (
    tester,
  ) async {
    final speech = _FakeCaptureSpeechService();
    await tester.pumpWidget(_buildTestApp(prefs, CapturePage(speech: speech)));
    await tester.pump();

    await tester.tap(find.byKey(const Key('captureQuickAddVoiceButton')));
    await tester.pump();
    speech.emitFinal('今天下午一点半进行答辩');
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<TextField>(
            find.byKey(const Key('captureQuickAddTextField')),
          )
          .controller
          ?.text,
      '今天下午一点半进行答辩',
    );
    expect(speech.stopCount, 1);
    expect(find.byType(CapturePage), findsOneWidget);
    expect(find.text('编辑任务'), findsNothing);
    expect(find.text('确认草稿'), findsNothing);
  });

  testWidgets('voice ignores restart taps until previous stop completes', (
    tester,
  ) async {
    final stopCompleter = Completer<void>();
    final speech = _FakeCaptureSpeechService(
      stopCompleter: stopCompleter,
    );
    await tester.pumpWidget(_buildTestApp(prefs, CapturePage(speech: speech)));
    await tester.pump();

    await tester.tap(find.byKey(const Key('captureQuickAddVoiceButton')));
    await tester.pump();
    speech.emitFinal('今天下午一点半进行答辩');
    await tester.pump();

    expect(speech.stopCount, 1);

    await tester.tap(find.byKey(const Key('captureQuickAddVoiceButton')));
    await tester.pump();

    expect(speech.initializeCount, 1);
    expect(speech.startCount, 1);

    stopCompleter.complete();
    await tester.pump();
    await tester.pump();

    expect(speech.initializeCount, 1);
    expect(speech.startCount, 1);

    await tester.tap(find.byKey(const Key('captureQuickAddVoiceButton')));
    await tester.pump();
    await tester.pump();

    expect(speech.initializeCount, 1);
    expect(speech.startCount, 2);
    expect(find.byTooltip('停止语音输入'), findsOneWidget);
  });

  testWidgets('voice init failure remains retryable', (tester) async {
    final speech = _FakeCaptureSpeechService(initializeResult: false);
    await tester.pumpWidget(_buildTestApp(prefs, CapturePage(speech: speech)));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('captureQuickAddVoiceButton')));
    await tester.pump();

    expect(speech.initializeCount, 2);
    expect(speech.startCount, 0);
    expect(
      find.text('语音输入无法启动，请允许 Allflow 使用麦克风后重试。'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('captureQuickAddVoiceButton')));
    await tester.pump();

    expect(speech.initializeCount, 3);
  });

  testWidgets('voice init platform exception disables voice entry', (
    tester,
  ) async {
    final speech = _FakeCaptureSpeechService(
      initializeError: PlatformException(
        code: 'recognizerNotAvailable',
        message: 'Speech recognition not available on this device',
      ),
    );
    await tester.pumpWidget(_buildTestApp(prefs, CapturePage(speech: speech)));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('captureQuickAddVoiceButton')));
    await tester.pump();

    expect(speech.initializeCount, 2);
    expect(speech.startCount, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('voice start platform exception shows feedback', (tester) async {
    final speech = _FakeCaptureSpeechService(
      startError: PlatformException(
        code: 'recognizerNotAvailable',
        message: 'Speech recognition not available on this device',
      ),
    );
    await tester.pumpWidget(_buildTestApp(prefs, CapturePage(speech: speech)));
    await tester.pump();

    await tester.tap(find.byKey(const Key('captureQuickAddVoiceButton')));
    await tester.pump();

    expect(
      find.text('语音输入无法启动，请允许 Allflow 使用麦克风后重试。'),
      findsOneWidget,
    );
    expect(speech.startCount, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('processing state prevents starting voice capture', (
    tester,
  ) async {
    final speech = _FakeCaptureSpeechService();
    await tester.pumpWidget(
      _buildTestApp(
        prefs,
        CapturePage(speech: speech),
        overrides: [
          captureDraftsProvider
              .overrideWith(_ProcessingCaptureDraftsNotifier.new),
        ],
      ),
    );
    await tester.pump();

    await tester.tap(
      find.byKey(const Key('captureQuickAddVoiceButton')),
      warnIfMissed: false,
    );
    await tester.pump();

    expect(speech.initializeCount, 1);
    expect(speech.startCount, 0);
  });

  testWidgets('processing overlay advances staged copy with blur transition', (
    tester,
  ) async {
    final speech = _FakeCaptureSpeechService();
    await tester.pumpWidget(
      _buildTestApp(
        prefs,
        CapturePage(speech: speech),
        overrides: [
          captureDraftsProvider
              .overrideWith(_ProcessingCaptureDraftsNotifier.new),
        ],
      ),
    );
    await tester.pump();

    expect(find.text('正在识别任务信息'), findsOneWidget);
    expect(find.text('正在识别标题、截止时间和课程信息'), findsNothing);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(find.byType(AppMotionBlurredTransition), findsWidgets);
    expect(find.byType(AppMotionTextPulse), findsOneWidget);
    expect(find.byKey(const Key('captureProcessingStatusTrack')), findsNothing);
    for (var i = 0; i < 5; i += 1) {
      expect(find.byKey(Key('captureProcessingStatusNode$i')), findsNothing);
    }

    await tester.pump(const Duration(milliseconds: 3000));
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('正在拆分多项任务'), findsOneWidget);
    expect(find.text('文本较长时需要更多时间，我正在继续整理'), findsNothing);
    expect(find.byType(LinearProgressIndicator), findsNothing);

    await tester.pump(const Duration(milliseconds: 3000));
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('正在提取截止事项'), findsOneWidget);
    expect(find.text('正在从长文本中提取多个截止事项'), findsNothing);

    await tester.pump(const Duration(milliseconds: 3000));
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('解析时间较长，请稍候'), findsOneWidget);
    expect(find.text('网络或文本长度可能导致等待变久，请稍候'), findsNothing);
    expect(find.byType(LinearProgressIndicator), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 250));

    expect(tester.takeException(), isNull);
  });

  testWidgets('tap while listening stops voice capture', (
    tester,
  ) async {
    final speech = _FakeCaptureSpeechService();
    await tester.pumpWidget(_buildTestApp(prefs, CapturePage(speech: speech)));
    await tester.pump();

    await tester.tap(find.byKey(const Key('captureQuickAddVoiceButton')));
    await tester.pumpAndSettle();
    final stopCountAfterStart = speech.stopCount;
    await tester.tap(find.byKey(const Key('captureQuickAddVoiceButton')));
    await tester.pumpAndSettle();

    expect(speech.initializeCount, 1);
    expect(speech.startCount, 1);
    expect(speech.stopCount, stopCountAfterStart + 1);
    expect(speech.cancelCount, 1);
    expect(find.byTooltip('停止语音输入'), findsNothing);
  });

  testWidgets('dispose stops listening', (tester) async {
    final speech = _FakeCaptureSpeechService();
    await tester.pumpWidget(_buildTestApp(prefs, CapturePage(speech: speech)));
    await tester.pump();

    await tester.tap(find.byKey(const Key('captureQuickAddVoiceButton')));
    await tester.pumpAndSettle();
    final stopCountAfterStart = speech.stopCount;
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();

    expect(speech.stopCount, stopCountAfterStart + 1);
  });

  testWidgets('dispose during pending speech start cancels late recognizer', (
    tester,
  ) async {
    final startCompleter = Completer<bool>();
    final speech = _FakeCaptureSpeechService(
      startCompleter: startCompleter,
    );
    await tester.pumpWidget(_buildTestApp(prefs, CapturePage(speech: speech)));
    await tester.pump();

    await tester.tap(find.byKey(const Key('captureQuickAddVoiceButton')));
    await tester.pump();
    expect(speech.startCount, 1);

    await tester.pumpWidget(const SizedBox.shrink());
    startCompleter.complete(true);
    await tester.pump();
    await tester.pump();

    expect(speech.isListening, isFalse);
    expect(speech.stopCount, 2);
    expect(speech.cancelCount, 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('back stops listening', (tester) async {
    final speech = _FakeCaptureSpeechService();
    await tester.pumpWidget(_buildTestApp(prefs, CapturePage(speech: speech)));
    await tester.pump();

    await tester.tap(find.byKey(const Key('captureQuickAddVoiceButton')));
    await tester.pump();
    await tester.tap(find.byTooltip('返回'));
    await tester.pump();

    expect(speech.stopCount, 1);
  });

  testWidgets('photo stops listening', (tester) async {
    final speech = _FakeCaptureSpeechService();
    await tester.pumpWidget(
      _buildTestApp(
        prefs,
        CapturePage(
          speech: speech,
          imagePicker: const _FakeCaptureImagePicker(),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.byKey(const Key('captureQuickAddVoiceButton')));
    await tester.pump();
    await tester.tap(find.byTooltip('添加附件'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('拍照'));
    await tester.pumpAndSettle();

    expect(speech.stopCount, 1);
  });

  testWidgets('gallery stops listening', (tester) async {
    final speech = _FakeCaptureSpeechService();
    await tester.pumpWidget(
      _buildTestApp(
        prefs,
        CapturePage(
          speech: speech,
          imagePicker: const _FakeCaptureImagePicker(),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.byKey(const Key('captureQuickAddVoiceButton')));
    await tester.pump();
    await tester.tap(find.byTooltip('添加附件'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('相册'));
    await tester.pumpAndSettle();

    expect(speech.stopCount, 1);
  });
}

class _FakeCaptureImagePicker implements CaptureImagePicker {
  const _FakeCaptureImagePicker();

  @override
  bool supportsCamera() => true;

  @override
  bool supportsGallery() => true;

  @override
  Future<String?> pickFromCamera() async => null;

  @override
  Future<String?> pickFromGallery() async => null;
}

Widget _buildTestApp(
  SharedPreferences prefs,
  Widget home, {
  List<Override> overrides = const [],
}) {
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      ...overrides,
    ],
    child: MaterialApp(
      locale: const Locale('zh', 'CN'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: home,
    ),
  );
}

class _ProcessingCaptureDraftsNotifier extends CaptureDraftsNotifier {
  @override
  CaptureDraftState build() {
    return const CaptureDraftState(isProcessing: true);
  }
}

class _SeededCaptureDraftsNotifier extends CaptureDraftsNotifier {
  _SeededCaptureDraftsNotifier(this._drafts);

  final List<Task> _drafts;

  @override
  CaptureDraftState build() => CaptureDraftState(drafts: _drafts);
}

class _FakeCaptureSpeechService implements CaptureSpeechService {
  _FakeCaptureSpeechService({
    this.initializeResult = true,
    this.initializeError,
    this.initializeCompleter,
    this.startError,
    this.startCompleter,
    this.stopCompleter,
  });

  final bool initializeResult;
  final Object? initializeError;
  final Completer<bool>? initializeCompleter;
  final Object? startError;
  final Completer<bool>? startCompleter;
  final Completer<void>? stopCompleter;
  int initializeCount = 0;
  int startCount = 0;
  int stopCount = 0;
  int cancelCount = 0;
  bool _isListening = false;
  ValueChanged<String>? _onResult;
  ValueChanged<String>? _onPartial;
  ValueChanged<bool>? _onListeningChanged;
  ValueChanged<String>? _onError;

  @override
  Future<bool> initialize() async {
    initializeCount += 1;
    final error = initializeError;
    if (error != null) throw error;
    final completer = initializeCompleter;
    if (completer != null) return completer.future;
    return initializeResult;
  }

  @override
  Future<bool> startListening({
    required ValueChanged<String> onResult,
    ValueChanged<String>? onPartial,
    ValueChanged<bool>? onListeningChanged,
    ValueChanged<String>? onError,
  }) async {
    startCount += 1;
    final error = startError;
    if (error != null) throw error;
    _onResult = onResult;
    _onPartial = onPartial;
    _onListeningChanged = onListeningChanged;
    _onError = onError;
    final completer = startCompleter;
    if (completer != null) {
      final started = await completer.future;
      _isListening = started;
      _onListeningChanged?.call(started);
      return started;
    }
    _isListening = true;
    _onListeningChanged?.call(true);
    return true;
  }

  @override
  Future<void> stopListening() async {
    stopCount += 1;
    final completer = stopCompleter;
    if (completer != null && !completer.isCompleted) {
      await completer.future;
    }
    _isListening = false;
    _onListeningChanged?.call(false);
  }

  @override
  Future<void> cancelListening() async {
    cancelCount += 1;
    _isListening = false;
    _onListeningChanged?.call(false);
  }

  @override
  bool get isListening => _isListening;

  void emitPartial(String text) {
    _onPartial?.call(text);
  }

  void emitFinal(String text) {
    _onResult?.call(text);
  }

  void emitStopped() {
    _isListening = false;
    _onListeningChanged?.call(false);
  }

  void emitError([String errorMsg = 'error_permission']) {
    _isListening = false;
    _onListeningChanged?.call(false);
    _onError?.call(errorMsg);
  }
}
