import 'dart:convert';

import 'package:allflow/core/mappers/space_mapper.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/features/spaces/data/space_task_template_repository.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/models/space_task_template.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late SpaceTaskTemplateRepository repository;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repository = SpaceTaskTemplateRepository(db);
    await db.spaceDao.insert(
      spaceToCompanion(
        Space(
          id: 'space-1',
          name: '项目小组',
          type: 'group',
          ownerId: 'owner-1',
        ),
      ),
    );
    await _addMember(db, 'member-1');
    await _addMember(db, 'member-2');
    await _addMember(db, 'admin-1', role: 'admin');
  });

  tearDown(() => db.close());

  test('saves shared templates locally and queues them for offline sync',
      () async {
    final saved = await repository.save(
      template: _template(),
      userId: 'member-1',
    );

    expect(saved.spaceId, 'space-1');
    expect(saved.createdBy, 'member-1');
    expect((await db.spaceTaskTemplateDao.getById(saved.id))?.title, '准备周会');
    final operation = (await db.syncOperationDao.getPending()).single;
    expect(operation.entityType, 'space_task_template');
    expect(operation.operation, 'create');
    expect(
      (jsonDecode(operation.payloadJson) as Map<String, dynamic>)['space_id'],
      'space-1',
    );
  });

  test('soft deletion is local immediately and syncs after a saved create',
      () async {
    final saved = await repository.save(
      template: _template(),
      userId: 'member-1',
    );
    final create = (await db.syncOperationDao.getPending()).single;
    await db.syncOperationDao.markSuccess(create.id);

    await repository.remove(template: saved, userId: 'member-1');

    expect(await db.spaceTaskTemplateDao.getById(saved.id), isNotNull);
    expect((await db.spaceTaskTemplateDao.getById(saved.id))?.deletedAt,
        isNotNull);
    expect(await repository.watchBySpace('space-1').first, isEmpty);
    final operation = (await db.syncOperationDao.getPending()).single;
    expect(operation.operation, 'delete');
    expect(
      (jsonDecode(operation.payloadJson) as Map<String, dynamic>)['deleted_at'],
      isNotNull,
    );
  });

  test('only active members can save; creator or admin can remove', () async {
    await expectLater(
      repository.save(template: _template(), userId: 'outsider'),
      throwsA(isA<SpaceTaskTemplatePermissionException>()),
    );

    final saved = await repository.save(
      template: _template(),
      userId: 'member-1',
    );
    await expectLater(
      repository.remove(template: saved, userId: 'member-2'),
      throwsA(isA<SpaceTaskTemplatePermissionException>()),
    );

    await repository.remove(template: saved, userId: 'admin-1');
    expect((await db.spaceTaskTemplateDao.getById(saved.id))?.deletedAt,
        isNotNull);
  });
}

SpaceTaskTemplate _template() => const SpaceTaskTemplate(
      id: '',
      name: '每周例会',
      title: '准备周会',
      note: '整理本周进度',
      isImportant: false,
      daysFromNow: 2,
      hour: 10,
      minute: 30,
      spaceId: 'space-1',
    );

Future<void> _addMember(
  AppDatabase db,
  String userId, {
  String role = 'member',
}) async {
  final now = DateTime.now();
  await db.spaceDao.upsertMember(
    LocalSpaceMembersCompanion.insert(
      id: 'row-$userId',
      spaceId: 'space-1',
      userId: userId,
      role: role,
      status: const Value('active'),
      joinedAt: now,
      updatedAt: Value(now),
    ),
  );
}
