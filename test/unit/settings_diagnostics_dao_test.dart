import 'package:allflow/data/local/app_database.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('reminder dao returns future reminders sorted by remind time', () async {
    final now = DateTime(2026, 6, 29, 10);

    await db.reminderDao.insert(
      _reminder(id: 'past', remindAt: now.subtract(const Duration(minutes: 1))),
    );
    await db.reminderDao.insert(
      _reminder(id: 'future-late', remindAt: now.add(const Duration(hours: 2))),
    );
    await db.reminderDao.insert(
      _reminder(id: 'future-soon', remindAt: now),
    );

    final reminders = await db.reminderDao.getFuture(now);

    expect(reminders.map((reminder) => reminder.id), [
      'future-soon',
      'future-late',
    ]);
  });

  test('sync operation dao returns recent operations by update time with limit',
      () async {
    final now = DateTime(2026, 6, 29, 10);

    await db.syncOperationDao.enqueueAll([
      _syncOperation(id: 'oldest', updatedAt: now),
      _syncOperation(
        id: 'newest',
        updatedAt: now.add(const Duration(minutes: 2)),
      ),
      _syncOperation(
        id: 'middle',
        updatedAt: now.add(const Duration(minutes: 1)),
      ),
    ]);

    final recent = await db.syncOperationDao.getRecent(limit: 2);

    expect(recent.map((op) => op.id), [
      'newest',
      'middle',
    ]);
  });
}

LocalRemindersCompanion _reminder({
  required String id,
  required DateTime remindAt,
}) {
  return LocalRemindersCompanion.insert(
    id: id,
    taskId: 'task-$id',
    userId: 'user-1',
    remindAt: remindAt,
    reminderType: 'custom',
    notificationId: id.hashCode,
  );
}

SyncOperationsCompanion _syncOperation({
  required String id,
  required DateTime updatedAt,
}) {
  return SyncOperationsCompanion.insert(
    id: id,
    entityType: 'task',
    entityId: 'task-$id',
    operation: 'update',
    payloadJson: '{}',
    status: const Value('pending'),
    createdAt: updatedAt,
    updatedAt: updatedAt,
  );
}
