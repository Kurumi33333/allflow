import 'package:allflow/features/capture/presentation/services/clipboard_capture_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  late Map<String, Object?>? clipInfo;
  late String? clipText;
  late int clipReads;

  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    SharedPreferences.setMockInitialValues({});
    clipInfo = null;
    clipText = null;
    clipReads = 0;
    messenger.setMockMethodCallHandler(
      ClipboardCaptureService.channel,
      (call) async => clipInfo,
    );
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method != 'Clipboard.getData') return null;
      clipReads++;
      return clipText == null ? null : {'text': clipText};
    });
  });

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    messenger.setMockMethodCallHandler(ClipboardCaptureService.channel, null);
    messenger.setMockMethodCallHandler(SystemChannels.platform, null);
  });

  Future<ClipboardCaptureService> service() async =>
      ClipboardCaptureService(await SharedPreferences.getInstance());

  test('offers a new text clip once', () async {
    clipInfo = {'hasText': true, 'timestamp': 100, 'sensitive': false};
    clipText = '  明天交报告 ';
    final capture = await service();

    expect(await capture.takeNewText(), '明天交报告');
    expect(await capture.takeNewText(), isNull);
    expect(clipReads, 1);

    clipInfo = {'hasText': true, 'timestamp': 200, 'sensitive': false};
    clipText = '周五开会';
    expect(await capture.takeNewText(), '周五开会');
  });

  test('never reads sensitive or non-text clips', () async {
    final capture = await service();
    clipText = 'secret';

    clipInfo = {'hasText': true, 'timestamp': 100, 'sensitive': true};
    expect(await capture.takeNewText(), isNull);
    clipInfo = {'hasText': false, 'timestamp': 200, 'sensitive': false};
    expect(await capture.takeNewText(), isNull);

    expect(clipReads, 0);
  });

  test('explicit read marks the clip seen', () async {
    clipInfo = {'hasText': true, 'timestamp': 100, 'sensitive': false};
    clipText = '买牛奶';
    final capture = await service();

    expect(await capture.readText(), '买牛奶');
    expect(await capture.takeNewText(), isNull);
  });

  test('stays quiet off Android', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    clipInfo = {'hasText': true, 'timestamp': 100, 'sensitive': false};
    clipText = '买牛奶';

    expect(await (await service()).takeNewText(), isNull);
    expect(clipReads, 0);
  });
}
