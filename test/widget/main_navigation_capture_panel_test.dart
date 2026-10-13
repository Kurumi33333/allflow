import 'package:allflow/core/providers/shared_preferences_provider.dart';
import 'package:allflow/data/sync/sync_runtime_status.dart';
import 'package:allflow/features/capture/presentation/pages/capture_page.dart';
import 'package:allflow/features/capture/presentation/providers/capture_drafts_provider.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_panel.dart';
import 'package:allflow/features/navigation/presentation/widgets/main_navigation_shell.dart';
import 'package:allflow/features/tasks/presentation/pages/edit_task_page.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/services/speech/speech_service.dart';
import 'package:allflow/shared/widgets/app_modal_bottom_panel.dart';
import 'package:allflow/shared/widgets/app_motion_blurred_transition.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  testWidgets('capture FAB opens focused panel without route change', (
    tester,
  ) async {
    await tester.pumpWidget(_buildApp(prefs, _FakeSpeech()));

    await tester.tap(find.byKey(const Key('bottom-tab-capture')));
    await tester.pump();

    final field = find.byKey(const Key('captureQuickAddTextField'));
    expect(field, findsOneWidget);
    expect(tester.widget<TextField>(field).focusNode?.hasFocus, isFalse);
    await _pumpPanelMotion(tester);
    expect(tester.widget<TextField>(field).focusNode?.hasFocus, isTrue);
    expect(find.byType(CapturePage), findsNothing);
    expect(find.text('current-page'), findsOneWidget);
    expect(find.byTooltip('添加附件'), findsOneWidget);
    expect(find.text('拍照'), findsNothing);
    expect(find.text('相册'), findsNothing);
    expect(find.byType(BackdropFilter), findsNothing);
    expect(find.byType(ImageFiltered), findsNothing);
  });

  testWidgets('capture panel explains the selected calendar date', (
    tester,
  ) async {
    await tester.pumpWidget(
      _buildApp(
        prefs,
        _FakeSpeech(),
        initialDueAt: DateTime(2026, 10, 11, 23, 59),
      ),
    );

    await tester.tap(find.byKey(const Key('bottom-tab-capture')));
    await _pumpPanelMotion(tester);

    expect(find.textContaining('默认安排在'), findsOneWidget);
    expect(find.textContaining('10月11日'), findsOneWidget);
  });

  testWidgets('system back closes panel before leaving current tab', (
    tester,
  ) async {
    await tester.pumpWidget(_buildApp(prefs, _FakeSpeech()));
    await tester.tap(find.byKey(const Key('bottom-tab-capture')));
    await _pumpPanelMotion(tester);

    await tester.binding.handlePopRoute();
    await _pumpPanelMotion(tester);

    expect(find.text('current-page'), findsOneWidget);
    expect(
      find.byKey(const Key('captureQuickAddTextField')),
      findsNothing,
    );
  });

  testWidgets('manual dismissal preserves capture text and time hint', (
    tester,
  ) async {
    await tester.pumpWidget(_buildApp(prefs, _FakeSpeech()));
    await tester.tap(find.byKey(const Key('bottom-tab-capture')));
    await _pumpPanelMotion(tester);

    await tester.enterText(
      find.byKey(const Key('captureQuickAddTextField')),
      '明天下午3点提交数学作业',
    );
    await tester.pump();
    expect(
        find.byKey(const Key('captureRecognizedTimeButton')), findsOneWidget);

    await tester.tapAt(const Offset(8, 8));
    await _pumpPanelMotion(tester);
    expect(
      find.byKey(const Key('captureQuickAddTextField')),
      findsNothing,
    );

    await tester.tap(find.byKey(const Key('bottom-tab-capture')));
    await _pumpPanelMotion(tester);

    final field = tester.widget<TextField>(
      find.byKey(const Key('captureQuickAddTextField')),
    );
    expect(field.controller?.text, '明天下午3点提交数学作业');
    expect(
        find.byKey(const Key('captureRecognizedTimeButton')), findsOneWidget);
  });

  testWidgets('panel voice partial fills input without auto submit', (
    tester,
  ) async {
    final speech = _FakeSpeech();
    await tester.pumpWidget(_buildApp(prefs, speech));
    await tester.tap(find.byKey(const Key('bottom-tab-capture')));
    await _pumpPanelMotion(tester);

    await tester.tap(find.byKey(const Key('captureQuickAddVoiceButton')));
    await tester.pump();
    speech.emitPartial('周五提交设计稿');
    await tester.pump();

    final field = tester.widget<TextField>(
      find.byKey(const Key('captureQuickAddTextField')),
    );
    expect(field.controller?.text, '周五提交设计稿');
    expect(find.byType(CapturePage), findsNothing);
  });

  testWidgets('processing panel blocks dismissal without blur', (tester) async {
    await tester.pumpWidget(
      _buildApp(
        prefs,
        _FakeSpeech(),
        dismissEnabled: false,
        overrides: [
          captureDraftsProvider
              .overrideWith(_ProcessingCaptureDraftsNotifier.new),
        ],
      ),
    );
    await tester.tap(find.byKey(const Key('bottom-tab-capture')));
    await _pumpPanelMotion(tester);

    expect(find.text('正在识别任务信息'), findsOneWidget);
    expect(find.byType(AppMotionBlurredTransition), findsNothing);

    await tester.tapAt(const Offset(8, 8));
    await tester.pump();

    expect(find.byKey(AppModalBottomPanel.surfaceKey), findsOneWidget);
  });

  testWidgets('opening edit page clears retained panel input', (tester) async {
    await tester.pumpWidget(_buildApp(prefs, _FakeSpeech()));
    await tester.tap(find.byKey(const Key('bottom-tab-capture')));
    await _pumpPanelMotion(tester);

    await tester.enterText(
      find.byKey(const Key('captureQuickAddTextField')),
      '明天下午3点提交数学作业',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('captureQuickAddSubmitButton')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(EditTaskPage), findsOneWidget);
    Navigator.of(tester.element(find.byType(EditTaskPage))).pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.byKey(const Key('bottom-tab-capture')));
    await _pumpPanelMotion(tester);
    final field = tester.widget<TextField>(
      find.byKey(const Key('captureQuickAddTextField')),
    );
    expect(field.controller?.text, isEmpty);
  });
}

Future<void> _pumpPanelMotion(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(milliseconds: 300));
}

Widget _buildApp(
  SharedPreferences prefs,
  CaptureSpeechService speech, {
  bool dismissEnabled = true,
  DateTime? initialDueAt,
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
      home: _CaptureNavigationHarness(
        speech: speech,
        dismissEnabled: dismissEnabled,
        initialDueAt: initialDueAt,
      ),
    ),
  );
}

class _CaptureNavigationHarness extends StatefulWidget {
  const _CaptureNavigationHarness({
    required this.speech,
    required this.dismissEnabled,
    this.initialDueAt,
  });

  final CaptureSpeechService speech;
  final bool dismissEnabled;
  final DateTime? initialDueAt;

  @override
  State<_CaptureNavigationHarness> createState() =>
      _CaptureNavigationHarnessState();
}

class _CaptureNavigationHarnessState extends State<_CaptureNavigationHarness> {
  var _created = false;
  var _visible = false;

  void _open() {
    setState(() {
      _created = true;
      _visible = true;
    });
  }

  void _close() {
    setState(() => _visible = false);
  }

  @override
  Widget build(BuildContext context) {
    return MainNavigationShell(
      selectedIndex: 0,
      pages: const [
        Center(child: Text('current-page')),
        SizedBox.shrink(),
        SizedBox.shrink(),
        SizedBox.shrink(),
      ],
      onTabSelected: (_) {},
      onCaptureTap: _open,
      onBackToHome: () {},
      capturePanelVisible: _visible,
      capturePanelDismissEnabled: widget.dismissEnabled,
      onCaptureDismiss: _close,
      capturePanel: _created
          ? CapturePanel(
              isActive: _visible,
              onDestinationOpening: _close,
              speech: widget.speech,
              initialDueAt: widget.initialDueAt,
            )
          : null,
      syncStatus: const SyncRuntimeStatus.idle(),
      hasPendingSharedTasks: false,
    );
  }
}

class _ProcessingCaptureDraftsNotifier extends CaptureDraftsNotifier {
  @override
  CaptureDraftState build() {
    return const CaptureDraftState(isProcessing: true);
  }
}

class _FakeSpeech implements CaptureSpeechService {
  ValueChanged<String>? _partial;
  var _listening = false;

  @override
  bool get isListening => _listening;

  @override
  Future<bool> initialize() async => true;

  @override
  Future<bool> startListening({
    required ValueChanged<String> onResult,
    ValueChanged<String>? onPartial,
    ValueChanged<bool>? onListeningChanged,
    ValueChanged<String>? onError,
  }) async {
    _listening = true;
    _partial = onPartial;
    onListeningChanged?.call(true);
    return true;
  }

  @override
  Future<void> stopListening() async {
    _listening = false;
  }

  @override
  Future<void> cancelListening() async {
    _listening = false;
  }

  void emitPartial(String text) {
    _partial?.call(text);
  }
}
