import 'dart:async';

import 'package:allflow/core/providers/database_provider.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/features/tasks/data/task_category_classifier.dart';
import 'package:allflow/features/tasks/domain/task_category.dart';
import 'package:allflow/features/tasks/domain/task_category_presets.dart';
import 'package:allflow/features/tasks/presentation/providers/task_actions_provider.dart';
import 'package:allflow/features/tasks/presentation/providers/task_category_analysis_provider.dart';
import 'package:allflow/features/tasks/presentation/providers/today_tasks_provider.dart';
import 'package:allflow/models/task.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _maxEventQueueDrainAttempts = 20;

void main() {
  late AppDatabase db;
  late _FakeTaskCategoryClassifier classifier;
  late ProviderContainer container;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    classifier = _FakeTaskCategoryClassifier();
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        taskCategoryClassifierProvider.overrideWithValue(classifier),
      ],
    );
    await container.read(todayTasksProvider.future);
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  test('createTask returns before background category classification finishes',
      () async {
    classifier.defer(TaskCategoryPresets.byKey('work')!);

    final created =
        await container.read(taskActionsProvider.notifier).createTask(
      Task(
        id: '',
        userId: 'user-1',
        title: '准备客户周会',
        dueAt: DateTime(2026, 6, 29, 10),
      ),
      reminderLeadMinutes: const [],
    );

    await classifier.started.future;

    expect(created.courseName, isEmpty);
    expect(container.read(taskCategoryAnalysisProvider), contains(created.id));

    classifier.completeDeferred();
    await _waitUntil(
      () => !container.read(taskCategoryAnalysisProvider).contains(created.id),
    );

    final latest = await container.read(taskRepositoryProvider).getById(
          created.id,
        );
    expect(latest?.courseName, '工作');
  });

  test('classifyIfNeeded writes the returned preset category', () async {
    classifier.nextResult = TaskCategoryPresets.byKey('health')!;
    final created = await container.read(todayTasksProvider.notifier).addTask(
          Task(
            id: '',
            userId: 'user-1',
            title: '晚上跑步',
            dueAt: DateTime(2026, 6, 29, 21),
          ),
        );

    await container
        .read(taskCategoryAnalysisProvider.notifier)
        .classifyIfNeeded(created);

    final latest = await container.read(taskRepositoryProvider).getById(
          created.id,
        );
    expect(latest?.courseName, '健康');
    expect(container.read(taskCategoryAnalysisProvider),
        isNot(contains(created.id)));
  });

  test('classifyIfNeeded does not overwrite a user-selected category',
      () async {
    classifier.defer(TaskCategoryPresets.byKey('work')!);
    final created = await container.read(todayTasksProvider.notifier).addTask(
          Task(
            id: '',
            userId: 'user-1',
            title: '整理学习资料',
            dueAt: DateTime(2026, 6, 29, 22),
          ),
        );

    final classifyFuture = container
        .read(taskCategoryAnalysisProvider.notifier)
        .classifyIfNeeded(created);
    await classifier.started.future;

    await container.read(todayTasksProvider.notifier).updateTask(
          created.copyWith(courseName: '学习'),
        );
    classifier.completeDeferred();
    await classifyFuture;

    final latest = await container.read(taskRepositoryProvider).getById(
          created.id,
        );
    expect(latest?.courseName, '学习');
  });
}

class _FakeTaskCategoryClassifier implements TaskCategoryClassifier {
  TaskCategory nextResult = TaskCategoryPresets.fallback;
  Completer<TaskCategory>? _deferredResult;
  Completer<void> started = Completer<void>();

  void defer(TaskCategory result) {
    nextResult = result;
    _deferredResult = Completer<TaskCategory>();
    started = Completer<void>();
  }

  void completeDeferred() {
    _deferredResult?.complete(nextResult);
    _deferredResult = null;
  }

  @override
  Future<TaskCategory> classify(Task task) async {
    if (!started.isCompleted) started.complete();
    final deferred = _deferredResult;
    if (deferred != null) return deferred.future;
    return nextResult;
  }
}

Future<void> _waitUntil(bool Function() predicate) async {
  for (var attempt = 0; attempt < _maxEventQueueDrainAttempts; attempt++) {
    if (predicate()) return;
    await Future<void>.delayed(Duration.zero);
  }
  fail('condition not met');
}
