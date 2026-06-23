import 'package:allflow/models/shared_task.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/models/task.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

abstract final class PerformanceBudget {
  const PerformanceBudget._();

  static const syncGood = Duration(milliseconds: 16);
  static const frame90Fps = Duration(microseconds: 11111);
  static const syncWarning = Duration(milliseconds: 32);
  static const widgetWarning = Duration(milliseconds: 100);
  static const syncHardLimit = Duration(milliseconds: 250);
  static const widgetHardLimit = Duration(seconds: 2);
  static const dataHardLimit = Duration(seconds: 3);
  static const maxInitialVisibleRows = 60;
  static const double settingsScrollDelta = 200;
}

class PerformanceResult {
  const PerformanceResult({
    required this.name,
    required this.elapsed,
    this.frames = const <FrameTiming>[],
  });

  final String name;
  final Duration elapsed;
  final List<FrameTiming> frames;

  bool get isWarning =>
      elapsed > PerformanceBudget.syncWarning ||
      elapsed > PerformanceBudget.widgetWarning;

  int get jankyFrameCount => frames.where((frame) {
        return frame.buildDuration > PerformanceBudget.frame90Fps ||
            frame.rasterDuration > PerformanceBudget.frame90Fps;
      }).length;

  String get summary {
    final millis = elapsed.inMicroseconds / 1000;
    if (frames.isEmpty) return '$name: ${millis}ms';
    return '$name: ${millis}ms, frames=${frames.length}, jank=$jankyFrameCount';
  }
}

PerformanceResult measureSync(String name, void Function() action) {
  final stopwatch = Stopwatch()..start();
  action();
  stopwatch.stop();
  final result = PerformanceResult(name: name, elapsed: stopwatch.elapsed);
  // ignore: avoid_print
  print(result.summary);
  return result;
}

Future<PerformanceResult> measureWidget(
  String name,
  Future<void> Function() action,
) async {
  final frames = <FrameTiming>[];
  void collectFrames(List<FrameTiming> timings) {
    frames.addAll(timings);
  }

  WidgetsBinding.instance.addTimingsCallback(collectFrames);
  final stopwatch = Stopwatch()..start();
  try {
    await action();
    stopwatch.stop();
    final result = PerformanceResult(
      name: name,
      elapsed: stopwatch.elapsed,
      frames: frames,
    );
    // ignore: avoid_print
    print(result.summary);
    return result;
  } finally {
    WidgetsBinding.instance.removeTimingsCallback(collectFrames);
  }
}

Future<PerformanceResult> measureAsync(
  String name,
  Future<void> Function() action,
) async {
  final stopwatch = Stopwatch()..start();
  await action();
  stopwatch.stop();
  final result = PerformanceResult(name: name, elapsed: stopwatch.elapsed);
  // ignore: avoid_print
  print(result.summary);
  return result;
}

List<Task> buildPerformanceTasks(
  int count, {
  TaskStatus status = TaskStatus.pending,
}) {
  final base = DateTime(2026, 6, 3, 9);
  return List.generate(count, (index) {
    final isCompleted = status == TaskStatus.completed;
    return Task(
      id: 'perf-task-$index',
      userId: 'perf-user',
      title: '性能任务 $index',
      dueAt: base.add(Duration(minutes: index % 1440)),
      isImportant: index.isEven,
      isCompleted: isCompleted,
      status: status,
      completedAt: isCompleted ? base.add(Duration(minutes: index)) : null,
      note: '性能备注 $index',
      sourceText: '性能来源 $index',
      createdAt: base.subtract(Duration(days: index % 30)),
      updatedAt: base.add(Duration(minutes: index)),
    );
  });
}

List<Space> buildPerformanceSpaces(int count) {
  final base = DateTime(2026, 6, 3, 9);
  return List.generate(
    count,
    (index) => Space(
      id: 'perf-space-$index',
      name: '性能空间 $index',
      type: index.isEven ? 'class' : 'group',
      memberCount: 20 + index,
      createdAt: base.subtract(Duration(days: index % 20)),
      updatedAt: base.add(Duration(minutes: index)),
    ),
  );
}

List<SharedTask> buildPerformanceSharedTasks(int count) {
  final base = DateTime(2026, 6, 3, 9);
  return List.generate(
    count,
    (index) => SharedTask(
      id: 'perf-shared-task-$index',
      title: '共享性能任务 $index',
      spaceId: 'perf-space-${index % 10}',
      spaceName: '性能空间 ${index % 10}',
      dueAt: base.add(Duration(minutes: index % 1440)),
      isImportant: index.isEven,
      note: '共享备注 $index',
      sourceText: '共享来源 $index',
      createdBy: 'perf-user',
      postedBy: '性能用户',
      createdAt: base.subtract(Duration(days: index % 30)),
      updatedAt: base.add(Duration(minutes: index)),
    ),
  );
}
