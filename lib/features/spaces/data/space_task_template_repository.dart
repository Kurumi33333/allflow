import 'dart:convert';

import 'package:allflow/core/mappers/space_task_template_mapper.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/data/sync/sync_operation_writer.dart';
import 'package:allflow/models/space_task_template.dart';
import 'package:uuid/uuid.dart';

class SpaceTaskTemplatePermissionException implements Exception {
  const SpaceTaskTemplatePermissionException(this.message);

  final String message;

  @override
  String toString() => message;
}

class SpaceTaskTemplateRepository {
  SpaceTaskTemplateRepository(this._db);

  static const _uuid = Uuid();
  static const _entityType = 'space_task_template';

  final AppDatabase _db;

  Stream<List<SpaceTaskTemplate>> watchBySpace(String spaceId) {
    return _db.spaceTaskTemplateDao.watchBySpace(spaceId).map(
          (rows) =>
              rows.map(spaceTaskTemplateFromLocal).toList(growable: false),
        );
  }

  Future<SpaceTaskTemplate> save({
    required SpaceTaskTemplate template,
    required String userId,
  }) async {
    final spaceId = template.spaceId;
    if (spaceId == null) {
      throw ArgumentError('空间模板必须属于一个空间');
    }
    final name = template.name.trim();
    final title = template.title.trim();
    if (name.isEmpty || title.isEmpty) {
      throw ArgumentError('模板名称和任务标题不能为空');
    }
    if (template.daysFromNow < 0 ||
        template.daysFromNow > 3650 ||
        template.hour < 0 ||
        template.hour > 23 ||
        template.minute < 0 ||
        template.minute > 59) {
      throw ArgumentError('模板时间无效');
    }
    await _requireActiveMember(spaceId: spaceId, userId: userId);

    final now = DateTime.now();
    final saved = SpaceTaskTemplate(
      id: _uuid.v4(),
      name: name,
      title: title,
      note: template.note,
      isImportant: template.isImportant,
      daysFromNow: template.daysFromNow,
      hour: template.hour,
      minute: template.minute,
      spaceId: spaceId,
      createdBy: userId,
    );
    final remoteJson = spaceTaskTemplateToRemoteJson(
      template: saved,
      createdAt: now,
      updatedAt: now,
    );
    await _db.transaction(() async {
      await _db.spaceTaskTemplateDao.insert(
        spaceTaskTemplateToCompanion(
          template: saved,
          createdAt: now,
          updatedAt: now,
        ),
      );
      await SyncOperationWriter(_db.syncOperationDao).enqueueOrMerge(
        entityType: _entityType,
        entityId: saved.id,
        operation: 'create',
        payloadJson: jsonEncode(remoteJson),
        now: now,
      );
    });
    return saved;
  }

  Future<void> remove({
    required SpaceTaskTemplate template,
    required String userId,
  }) async {
    final spaceId = template.spaceId;
    if (spaceId == null) return;
    final row = await _db.spaceTaskTemplateDao.getById(template.id);
    if (row == null || row.deletedAt != null) return;
    await _requireManager(
      spaceId: spaceId,
      userId: userId,
      createdBy: row.createdBy,
    );

    final now = DateTime.now();
    final deletedTemplate = spaceTaskTemplateFromLocal(row);
    final payload = spaceTaskTemplateToRemoteJson(
      template: deletedTemplate,
      createdAt: row.createdAt,
      updatedAt: now,
      deletedAt: now,
    );
    await _db.transaction(() async {
      await _db.spaceTaskTemplateDao.softDelete(row.id, now);
      await SyncOperationWriter(_db.syncOperationDao).enqueueOrMerge(
        entityType: _entityType,
        entityId: row.id,
        operation: 'delete',
        payloadJson: jsonEncode(payload),
        now: now,
      );
    });
  }

  Future<void> _requireActiveMember({
    required String spaceId,
    required String userId,
  }) async {
    final space = await _db.spaceDao.getById(spaceId);
    final member = await _db.spaceDao.getMemberBySpaceAndUser(
      spaceId: spaceId,
      userId: userId,
    );
    if (space == null ||
        space.deletedAt != null ||
        (space.ownerId != userId && member?.status != 'active')) {
      throw const SpaceTaskTemplatePermissionException(
        '只有当前空间成员可以保存空间模板',
      );
    }
  }

  Future<void> _requireManager({
    required String spaceId,
    required String userId,
    required String createdBy,
  }) async {
    final space = await _db.spaceDao.getById(spaceId);
    final member = await _db.spaceDao.getMemberBySpaceAndUser(
      spaceId: spaceId,
      userId: userId,
    );
    final isActive = member?.status == 'active' || space?.ownerId == userId;
    final canManage = createdBy == userId ||
        space?.ownerId == userId ||
        (member?.status == 'active' &&
            (member?.role == 'owner' || member?.role == 'admin'));
    if (space == null || space.deletedAt != null || !isActive || !canManage) {
      throw const SpaceTaskTemplatePermissionException(
        '只有模板创建者或空间管理员可以删除该模板',
      );
    }
  }
}
