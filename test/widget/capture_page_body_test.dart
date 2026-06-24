import 'package:allflow/features/capture/presentation/widgets/capture_page_body.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
      'photo and gallery are collected in the quick add attachment menu',
      (tester) async {
    final controller = TextEditingController();
    var photoTapped = false;
    var galleryTapped = false;

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh', 'CN'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Scaffold(
          body: CapturePageBody(
            isDark: false,
            controller: controller,
            quickAddSubmitText: '智能创建任务',
            recognitionHint: '',
            hasRecognizedDueAt: false,
            onInputChanged: (_) {},
            onQuickAddSubmit: () {},
            onVoiceInputTap: () {},
            onPhotoTap: () => photoTapped = true,
            onGalleryTap: () => galleryTapped = true,
          ),
        ),
      ),
    );
    expect(find.text('拍照'), findsNothing);
    expect(find.text('相册'), findsNothing);
    expect(find.byTooltip('添加附件'), findsOneWidget);

    await tester.tap(find.byTooltip('添加附件'));
    await tester.pumpAndSettle();
    expect(find.text('拍照'), findsOneWidget);
    expect(find.text('相册'), findsOneWidget);

    await tester.tap(find.text('拍照'));
    await tester.pumpAndSettle();
    expect(photoTapped, isTrue);

    await tester.tap(find.byTooltip('添加附件'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('相册'));
    await tester.pumpAndSettle();
    expect(galleryTapped, isTrue);
  });

  testWidgets('passes disabled voice state into quick add section',
      (tester) async {
    final controller = TextEditingController();
    var voiceTapped = false;

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh', 'CN'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Scaffold(
          body: CapturePageBody(
            isDark: false,
            controller: controller,
            quickAddSubmitText: '智能创建任务',
            recognitionHint: '',
            hasRecognizedDueAt: false,
            voiceEnabled: false,
            voiceUnavailableMessage: '当前设备未安装或未启用系统语音识别',
            onInputChanged: (_) {},
            onQuickAddSubmit: () {},
            onVoiceInputTap: () => voiceTapped = true,
            onPhotoTap: () {},
            onGalleryTap: () {},
          ),
        ),
      ),
    );

    expect(find.byTooltip('当前设备未安装或未启用系统语音识别'), findsOneWidget);
    await tester.tap(find.byKey(const Key('captureQuickAddVoiceButton')));
    await tester.pump();
    expect(voiceTapped, isFalse);
  });
}
