import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('time-sensitive task pages subscribe to active now ticks', () {
    final provider = File(
      'lib/core/providers/active_now_provider.dart',
    ).readAsStringSync();
    expect(provider, contains('activeNowTickInterval'));
    expect(provider, contains('StreamProvider.autoDispose<DateTime>'));
    expect(provider, contains('Stream<DateTime>.periodic'));

    final inbox = File(
      'lib/features/home/presentation/pages/inbox_page.dart',
    ).readAsStringSync();
    final calendar = File(
      'lib/features/calendar/presentation/pages/calendar_page.dart',
    ).readAsStringSync();

    expect(inbox, contains('activeNowProvider'));
    expect(calendar, contains('activeNowProvider'));
  });
}
