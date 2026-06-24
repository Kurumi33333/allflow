import 'package:allflow/core/providers/shared_preferences_provider.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/features/capture/presentation/pages/capture_page.dart';
import 'package:allflow/features/capture/presentation/services/capture_image_recognition_service.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  testWidgets('gallery image OCR submits recognized text directly',
      (tester) async {
    final submittedTexts = <String>[];

    await tester.pumpWidget(
      _buildTestApp(
        prefs,
        CapturePage(
          imagePicker: _FakeCaptureImagePicker(galleryPath: 'notice.png'),
          imageRecognitionService:
              const _FakeCaptureImageRecognitionService('明天交数学作业'),
          recognizedImageTextSubmitter: (text) async {
            submittedTexts.add(text);
          },
        ),
      ),
    );

    await _openAttachmentMenu(tester);
    await tester.tap(find.text('相册'));
    await tester.pumpAndSettle();

    expect(find.text('OCR 文本预览'), findsNothing);
    expect(submittedTexts, ['明天交数学作业']);
  });

  testWidgets('camera image OCR submits recognized text directly',
      (tester) async {
    final submittedTexts = <String>[];

    await tester.pumpWidget(
      _buildTestApp(
        prefs,
        CapturePage(
          imagePicker: _FakeCaptureImagePicker(photoPath: 'camera_notice.png'),
          imageRecognitionService:
              const _FakeCaptureImageRecognitionService('后天交实验报告'),
          recognizedImageTextSubmitter: (text) async {
            submittedTexts.add(text);
          },
        ),
      ),
    );

    await _openAttachmentMenu(tester);
    await tester.tap(find.text('拍照'));
    await tester.pumpAndSettle();

    expect(find.text('OCR 文本预览'), findsNothing);
    expect(submittedTexts, ['后天交实验报告']);
  });

  testWidgets('cancelled gallery pick stays on capture page', (tester) async {
    await tester.pumpWidget(
      _buildTestApp(
        prefs,
        CapturePage(
          imagePicker: _FakeCaptureImagePicker(),
          imageRecognitionService:
              const _FakeCaptureImageRecognitionService('明天交数学作业'),
        ),
      ),
    );

    await _openAttachmentMenu(tester);
    await tester.tap(find.text('相册'));
    await tester.pumpAndSettle();

    expect(find.byType(CapturePage), findsOneWidget);
    expect(find.text('OCR 文本预览'), findsNothing);
  });

  testWidgets('empty OCR result stays on capture page', (tester) async {
    await tester.pumpWidget(
      _buildTestApp(
        prefs,
        CapturePage(
          imagePicker: _FakeCaptureImagePicker(galleryPath: 'notice.png'),
          imageRecognitionService:
              const _FakeCaptureImageRecognitionService('   '),
        ),
      ),
    );

    await _openAttachmentMenu(tester);
    await tester.tap(find.text('相册'));
    await tester.pumpAndSettle();

    expect(find.byType(CapturePage), findsOneWidget);
    expect(find.text('OCR 文本预览'), findsNothing);
    expect(find.text('未识别到文字'), findsOneWidget);
    expect(tester.widget<SnackBar>(find.byType(SnackBar)).duration,
        AppMotion.feedbackSnackBarDuration);
  });

  testWidgets('image picker plugin missing shows restart feedback',
      (tester) async {
    await tester.pumpWidget(
      _buildTestApp(
        prefs,
        CapturePage(
          imagePicker: _MissingPluginCaptureImagePicker(),
          imageRecognitionService:
              const _FakeCaptureImageRecognitionService('明天交数学作业'),
        ),
      ),
    );

    await _openAttachmentMenu(tester);
    await tester.tap(find.text('相册'));
    await tester.pump();

    expect(find.text('图片选择器未就绪，请重启应用'), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('unsupported camera shows platform-specific feedback',
      (tester) async {
    await tester.pumpWidget(
      _buildTestApp(
        prefs,
        CapturePage(
          imagePicker: _UnsupportedCameraImagePicker(),
          imageRecognitionService:
              const _FakeCaptureImageRecognitionService('后天交实验报告'),
        ),
      ),
    );

    await _openAttachmentMenu(tester);
    await tester.tap(find.text('拍照'));
    await tester.pump();

    expect(find.text('当前设备不支持拍照，请改用相册'), findsOneWidget);
    expect(find.text('OCR 文本预览'), findsNothing);
  });

  testWidgets('gallery falls back to file picker when image picker fails',
      (tester) async {
    final submittedTexts = <String>[];

    await tester.pumpWidget(
      _buildTestApp(
        prefs,
        CapturePage(
          imagePicker: const _FallbackCaptureImagePicker(
            fallbackPath: 'fallback_notice.png',
          ),
          imageRecognitionService:
              const _FakeCaptureImageRecognitionService('周五提交周报'),
          recognizedImageTextSubmitter: (text) async {
            submittedTexts.add(text);
          },
        ),
      ),
    );

    await _openAttachmentMenu(tester);
    await tester.tap(find.text('相册'));
    await tester.pumpAndSettle();

    expect(find.text('OCR 文本预览'), findsNothing);
    expect(submittedTexts, ['周五提交周报']);
  });

  testWidgets('stale processing flag does not block capture page',
      (tester) async {
    await prefs.setBool('capture.processing', true);

    await tester.pumpWidget(
      _buildTestApp(
        prefs,
        const CapturePage(
          imagePicker: _FakeCaptureImagePicker(),
          imageRecognitionService: _FakeCaptureImageRecognitionService(''),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('正在解析任务'), findsNothing);
    expect(find.byTooltip('添加附件'), findsOneWidget);
    expect(prefs.getBool('capture.processing'), isNull);
  });
}

Future<void> _openAttachmentMenu(WidgetTester tester) async {
  await tester.tap(find.byTooltip('添加附件'));
  await tester.pumpAndSettle();
}

Widget _buildTestApp(SharedPreferences prefs, Widget home) {
  return ProviderScope(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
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

class _FakeCaptureImagePicker implements CaptureImagePicker {
  const _FakeCaptureImagePicker({
    this.photoPath,
    this.galleryPath,
  });

  final String? photoPath;
  final String? galleryPath;

  @override
  bool supportsCamera() => true;

  @override
  bool supportsGallery() => true;

  @override
  Future<String?> pickFromCamera() async => photoPath;

  @override
  Future<String?> pickFromGallery() async => galleryPath;
}

class _FakeCaptureImageRecognitionService
    implements CaptureImageRecognitionService {
  const _FakeCaptureImageRecognitionService(this.text);

  final String text;

  @override
  Future<String> recognizeText(String imagePath) async => text;
}

class _MissingPluginCaptureImagePicker implements CaptureImagePicker {
  @override
  bool supportsCamera() => true;

  @override
  bool supportsGallery() => true;

  @override
  Future<String?> pickFromCamera() async =>
      throw MissingPluginException('camera picker missing');

  @override
  Future<String?> pickFromGallery() async =>
      throw MissingPluginException('gallery picker missing');
}

class _UnsupportedCameraImagePicker implements CaptureImagePicker {
  @override
  bool supportsCamera() => false;

  @override
  bool supportsGallery() => true;

  @override
  Future<String?> pickFromCamera() async => 'camera_notice.png';

  @override
  Future<String?> pickFromGallery() async => 'gallery_notice.png';
}

class _FallbackCaptureImagePicker implements CaptureImagePicker {
  const _FallbackCaptureImagePicker({required this.fallbackPath});

  final String fallbackPath;

  @override
  bool supportsCamera() => true;

  @override
  bool supportsGallery() => true;

  @override
  Future<String?> pickFromCamera() async => 'camera_notice.png';

  @override
  Future<String?> pickFromGallery() {
    return ImagePickerCaptureImagePicker(
      imagePicker: _FailingImagePicker(),
      galleryFilePicker: _FakeGalleryFilePicker(fallbackPath),
    ).pickFromGallery();
  }
}

class _FailingImagePicker extends ImagePicker {
  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) {
    throw PlatformException(code: 'photo_picker_failed');
  }
}

class _FakeGalleryFilePicker implements CaptureGalleryFilePicker {
  const _FakeGalleryFilePicker(this.path);

  final String path;

  @override
  Future<String?> pickImageFile() async => path;
}
