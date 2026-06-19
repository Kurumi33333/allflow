import 'package:allflow/services/display/display_refresh_rate_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('allflow/display_refresh_rate');

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('sends high refresh preference to platform channel', () async {
    final calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return true;
    });

    final applied =
        await DisplayRefreshRateService.setHighRefreshRateEnabled(false);

    expect(applied, isTrue);
    expect(calls, hasLength(1));
    expect(calls.single.method, 'setHighRefreshRateEnabled');
    expect(calls.single.arguments, {'enabled': false});
  });

  test('reads display refresh rate snapshot from platform channel', () async {
    final calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return {
        'currentRefreshRate': 120.0,
        'preferredRefreshRate': 120.0,
        'highestRefreshRate': 144.0,
      };
    });

    final snapshot = await DisplayRefreshRateService.getRefreshRateSnapshot();

    expect(snapshot, isNotNull);
    expect(snapshot!.currentRefreshRate, 120.0);
    expect(snapshot.preferredRefreshRate, 120.0);
    expect(snapshot.highestRefreshRate, 144.0);
    expect(calls, hasLength(1));
    expect(calls.single.method, 'getRefreshRateSnapshot');
  });
}
