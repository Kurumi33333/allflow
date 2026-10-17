import 'dart:async';

import 'package:allflow/data/sync/shared_space_realtime_sync.dart';
// ignore: depend_on_referenced_packages
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeSource implements SharedSpaceEventSource {
  int listens = 0;
  int cancels = 0;
  late StreamController<void> controller;

  @override
  Stream<void> events() {
    controller = StreamController<void>(
      onListen: () => listens++,
      onCancel: () => cancels++,
    );
    return controller.stream;
  }

  void emit() => controller.add(null);
}

void main() {
  late _FakeSource source;
  late int syncs;
  late SharedSpaceRealtimeSync realtime;
  const debounce = Duration(milliseconds: 1500);

  void setUpRealtime() {
    source = _FakeSource();
    syncs = 0;
    realtime = SharedSpaceRealtimeSync(
      source: source,
      requestSync: () async => syncs++,
    );
  }

  test('does not subscribe while signed out', () {
    fakeAsync((async) {
      setUpRealtime();
      realtime.setForeground(false);
      realtime.setForeground(true);
      expect(source.listens, 0);
      expect(realtime.isSubscribed, isFalse);
    });
  });

  test('event triggers one debounced sync', () {
    fakeAsync((async) {
      setUpRealtime();
      realtime.setSignedIn(true);
      expect(source.listens, 1);
      source.emit();
      async.elapse(const Duration(milliseconds: 1000));
      expect(syncs, 0);
      async.elapse(const Duration(milliseconds: 600));
      expect(syncs, 1);
    });
  });

  test('burst of events coalesces into a single sync', () {
    fakeAsync((async) {
      setUpRealtime();
      realtime.setSignedIn(true);
      for (var i = 0; i < 5; i++) {
        source.emit();
        async.elapse(const Duration(milliseconds: 500));
      }
      async.elapse(debounce);
      expect(syncs, 1);
    });
  });

  test('background unsubscribes; resume resubscribes and syncs once', () {
    fakeAsync((async) {
      setUpRealtime();
      realtime.setSignedIn(true);
      source.emit();
      realtime.setForeground(false);
      async.flushMicrotasks();
      expect(source.cancels, 1);
      expect(realtime.isSubscribed, isFalse);
      async.elapse(debounce * 2);
      expect(syncs, 0, reason: 'pending debounce cancelled on background');

      realtime.setForeground(true);
      expect(source.listens, 2);
      async.elapse(debounce);
      expect(syncs, 1);
    });
  });

  test('sign-out stops the subscription', () {
    fakeAsync((async) {
      setUpRealtime();
      realtime.setSignedIn(true);
      realtime.setSignedIn(false);
      async.flushMicrotasks();
      expect(source.cancels, 1);
      realtime.setForeground(false);
      realtime.setForeground(true);
      expect(source.listens, 1);
    });
  });
}
