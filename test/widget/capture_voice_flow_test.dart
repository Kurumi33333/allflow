import 'dart:async';

import 'package:allflow/core/providers/shared_preferences_provider.dart';
import 'package:allflow/features/capture/presentation/pages/capture_page.dart';
import 'package:allflow/features/capture/presentation/providers/capture_drafts_provider.dart';
import 'package:allflow/features/capture/presentation/services/capture_image_recognition_service.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_round_icon_action.dart';
import 'package:allflow/l10n/app_localizations.dart';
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
    expect(find.text('正在聆听，请说话...'), findsOneWidget);
    expect(
      tester
          .widget<TextField>(
            find.byKey(const Key('captureQuickAddTextField')),
          )
          .controller
          ?.text,
      '明天下午3点',
    );
    expect(find.textContaining('已识别时间'), findsNothing);
    speech.emitStopped();
    await tester.pump();
    expect(find.textContaining('已识别时间'), findsOneWidget);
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

    expect(find.text('正在启动语音识别...'), findsOneWidget);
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

    expect(find.text('正在聆听，请说话...'), findsOneWidget);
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
    expect(find.text('正在启动语音识别...'), findsOneWidget);

    await tester.tap(find.byKey(const Key('captureQuickAddVoiceButton')));
    await tester.pump();

    expect(speech.stopCount, 1);
    expect(speech.cancelCount, 1);

    startCompleter.complete(true);
    await tester.pump();
    await tester.pump();

    expect(speech.stopCount, 2);
    expect(speech.cancelCount, 2);
    expect(find.text('正在启动语音识别...'), findsNothing);
    expect(find.text('正在聆听，请说话...'), findsNothing);
  });

  testWidgets('speech status and error callbacks clear listening state', (
    tester,
  ) async {
    final speech = _FakeCaptureSpeechService();
    await tester.pumpWidget(_buildTestApp(prefs, CapturePage(speech: speech)));
    await tester.pump();

    await tester.tap(find.byKey(const Key('captureQuickAddVoiceButton')));
    await tester.pump();
    expect(find.text('正在聆听，请说话...'), findsOneWidget);

    speech.emitStopped();
    await tester.pump();
    expect(find.text('正在聆听，请说话...'), findsNothing);
    expect(
      find.text('语音识别未能启动，请检查 Allflow 和系统语音引擎的麦克风权限'),
      findsNothing,
    );
    speech.emitError('error_permission');
    await tester.pump();
    expect(
      find.text('语音识别未能启动，请检查 Allflow 和系统语音引擎的麦克风权限'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('captureQuickAddVoiceButton')));
    await tester.pump();
    speech.emitError('error_speech_timeout');
    await tester.pump();

    expect(find.text('没有听到语音，请再试一次'), findsOneWidget);
    expect(
      find.text('语音识别未能启动，请检查 Allflow 和系统语音引擎的麦克风权限'),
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
    expect(find.text('正在聆听，请说话...'), findsOneWidget);
  });

  testWidgets('voice init failure remains retryable', (tester) async {
    final speech = _FakeCaptureSpeechService(initializeResult: false);
    await tester.pumpWidget(_buildTestApp(prefs, CapturePage(speech: speech)));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('captureQuickAddVoiceButton')));
    await tester.pump();

    expect(speech.initializeCount, 2);
    expect(speech.startCount, 0);
    expect(find.text('当前设备未安装或未启用系统语音识别'), findsOneWidget);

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

    expect(find.text('当前设备未安装或未启用系统语音识别'), findsOneWidget);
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
    expect(find.text('正在聆听，请说话...'), findsNothing);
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
    await tester.pump();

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
    await tester.pump();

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

class _FakeCaptureSpeechService implements CaptureSpeechService {
  _FakeCaptureSpeechService({
    this.initializeResult = true,
    this.initializeError,
    this.startError,
    this.startCompleter,
    this.stopCompleter,
  });

  final bool initializeResult;
  final Object? initializeError;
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
