import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

const activeNowTickInterval = Duration(minutes: 1);

final activeNowProvider = StreamProvider.autoDispose<DateTime>((ref) async* {
  yield DateTime.now();
  yield* Stream<DateTime>.periodic(
    activeNowTickInterval,
    (_) => DateTime.now(),
  );
});
