import 'package:allflow/features/tasks/presentation/actions/task_reschedule_undo.dart';
import 'package:allflow/models/task.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('captures only tasks whose due date actually changed', () {
    final originalTasks = [
      _task('moved', DateTime(2026, 10, 10, 9)),
      _task('unchanged', DateTime(2026, 10, 10, 10)),
    ];
    final targetDate = DateTime(2026, 10, 12, 9);

    final entries = taskRescheduleUndoEntries(
      originalTasks: originalTasks,
      targetDueAtByTaskId: {
        'moved': targetDate,
        'unchanged': DateTime(2026, 10, 12, 10),
      },
      currentTasks: [
        originalTasks.first.copyWith(dueAt: targetDate),
        originalTasks.last,
      ],
    );

    expect(entries, [
      (originalTask: originalTasks.first, movedDueAt: targetDate),
    ]);
  });

  test('undo restores unchanged pending tasks and skips later edits', () async {
    final originalTasks = [
      _task('restore', DateTime(2026, 10, 10, 9)),
      _task('edited', DateTime(2026, 10, 10, 10)),
      _task('completed', DateTime(2026, 10, 10, 11)),
    ];
    final movedDueAt = DateTime(2026, 10, 12, 9);
    final currentTasks = [
      originalTasks[0].copyWith(dueAt: movedDueAt),
      originalTasks[1].copyWith(dueAt: DateTime(2026, 10, 13, 10)),
      originalTasks[2].copyWith(dueAt: movedDueAt, isCompleted: true),
    ];
    final entries = [
      for (var index = 0; index < originalTasks.length; index++)
        (originalTask: originalTasks[index], movedDueAt: movedDueAt),
    ];

    final result = await undoTaskReschedules(
      entries: entries,
      currentTaskForId: (id) =>
          currentTasks.where((task) => task.id == id).firstOrNull,
      rescheduleTask: (task, dueAt) async {
        final index =
            currentTasks.indexWhere((current) => current.id == task.id);
        currentTasks[index] = currentTasks[index].copyWith(dueAt: dueAt);
      },
    );

    expect(result.restoredCount, 1);
    expect(result.failedCount, 2);
    expect(currentTasks[0].dueAt, originalTasks[0].dueAt);
    expect(currentTasks[1].dueAt, DateTime(2026, 10, 13, 10));
    expect(currentTasks[2].isCompleted, isTrue);
    expect(currentTasks[2].dueAt, movedDueAt);
  });
}

Task _task(String id, DateTime dueAt) => Task(
      id: id,
      userId: 'user-1',
      title: id,
      dueAt: dueAt,
    );
