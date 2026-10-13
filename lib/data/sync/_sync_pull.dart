part of 'sync_engine.dart';

extension SyncEnginePull on SyncEngine {
  Future<void> forceFullSync() {
    return pullFromRemote(
      since: DateTime.fromMillisecondsSinceEpoch(SyncEngine._epoch),
    );
  }

  Future<void> pullFromRemote({DateTime? since}) async {
    if (_isPulling) {
      SyncLog.info('pull skipped: already pulling');
      return;
    }
    _isPulling = true;
    final pullStartedAt = DateTime.now().toUtc();
    final userId = _currentUserIdProvider();
    final taskSinceDate = _resolveSince(
      explicitSince: since,
      userId: userId,
      entityType: 'task',
    );
    final courseSinceDate = _resolveSince(
      explicitSince: since,
      userId: userId,
      entityType: 'course',
    );
    final spaceSinceDate = _resolveSince(
      explicitSince: since,
      userId: userId,
      entityType: 'space',
    );
    final spaceMemberSinceDate = _resolveSince(
      explicitSince: since,
      userId: userId,
      entityType: 'space_member',
    );
    final sharedTaskSinceDate = _resolveSince(
      explicitSince: since,
      userId: userId,
      entityType: 'shared_task',
    );
    final updateEventSinceDate = _resolveSince(
      explicitSince: since,
      userId: userId,
      entityType: 'shared_task_update_event',
    );
    final spaceTaskTemplateSinceDate = _resolveSince(
      explicitSince: since,
      userId: userId,
      entityType: 'space_task_template',
    );
    SyncLog.info(
      'pull start: taskSince=${taskSinceDate.toIso8601String()} courseSince=${courseSinceDate.toIso8601String()}',
    );
    _setStatus(const SyncRuntimeStatus(phase: SyncPhase.pulling));
    try {
      final remoteTasks = await _taskClient.fetchSince(taskSinceDate);
      final remoteTaskIds =
          remoteTasks.map((row) => row['id'] as String).toList();
      final localTasksFuture = _db.taskDao.getByIds(remoteTaskIds);
      final outstandingOpsFuture = _db.syncOperationDao.getOutstanding();
      final localTasks = await localTasksFuture;
      final outstandingOps = await outstandingOpsFuture;
      final localTasksById = {
        for (final task in localTasks) task.id: task,
      };
      final pendingDeleteIds = {
        for (final op in outstandingOps)
          if (op.entityType == 'task' && op.operation == 'delete') op.entityId,
      };
      final taskUpserts = <LocalTasksCompanion>[];
      var insertedTasks = 0;
      var updatedTasks = 0;
      for (final remote in remoteTasks) {
        final id = remote['id'] as String;
        if (pendingDeleteIds.contains(id)) continue;
        final local = localTasksById[id];
        if (local == null) {
          taskUpserts.add(_taskFromRemote(remote));
          insertedTasks += 1;
        } else if (_conflictResolver.remoteWins(
          local: {'updated_at': local.updatedAt.toIso8601String()},
          remote: {'updated_at': remote['updated_at'] as String},
        )) {
          taskUpserts.add(_taskFromRemote(remote));
          updatedTasks += 1;
        }
      }
      await _db.transaction(() => _db.taskDao.upsertAll(taskUpserts));
      await _writeCursorIfPossible(
        userId: userId,
        entityType: 'task',
        remoteRows: remoteTasks,
        fallback: pullStartedAt,
      );
      SyncLog.info(
        'pull tasks done: fetched=${remoteTasks.length} inserted=$insertedTasks updated=$updatedTasks',
      );
      _setStatus(
        SyncRuntimeStatus(
          phase: SyncPhase.pulling,
          completed: remoteTasks.length,
          total: remoteTasks.length,
        ),
      );

      final remoteCourses = await _courseClient.fetchSince(courseSinceDate);
      final localCourses = await _db.courseDao.getByIds(
        remoteCourses.map((row) => row['id'] as String),
      );
      final localCoursesById = {
        for (final course in localCourses) course.id: course,
      };
      final courseUpserts = <LocalCoursesCompanion>[];
      var insertedCourses = 0;
      var updatedCourses = 0;
      for (final remote in remoteCourses) {
        final local = localCoursesById[remote['id'] as String];
        if (local == null) {
          courseUpserts.add(_courseFromRemote(remote));
          insertedCourses += 1;
        } else if (_conflictResolver.remoteWins(
          local: {'updated_at': local.updatedAt.toIso8601String()},
          remote: {'updated_at': remote['updated_at'] as String},
        )) {
          courseUpserts.add(_courseFromRemote(remote));
          updatedCourses += 1;
        }
      }
      await _db.transaction(() => _db.courseDao.upsertAll(courseUpserts));
      await _writeCursorIfPossible(
        userId: userId,
        entityType: 'course',
        remoteRows: remoteCourses,
        fallback: pullStartedAt,
      );
      await _hydrateTaskCourseNames(remoteTasks);
      SyncLog.info(
        'pull courses done: fetched=${remoteCourses.length} inserted=$insertedCourses updated=$updatedCourses',
      );

      final remoteSpaces = await _spaceClient.fetchSince(spaceSinceDate);
      final spaceUpserts = <LocalSpacesCompanion>[];
      final nestedMemberUpserts = <LocalSpaceMembersCompanion>[];
      for (final remote in remoteSpaces) {
        spaceUpserts.add(spaceFromRemote(remote));
        final members = remote['space_members'];
        if (members is List) {
          for (final member in members) {
            nestedMemberUpserts.add(
              spaceMemberFromRemote(Map<String, dynamic>.from(member as Map)),
            );
          }
        }
      }
      await _db.transaction(() async {
        await _db.spaceDao.upsertAllSpaces(spaceUpserts);
        await _db.spaceDao.upsertAllMembers(nestedMemberUpserts);
      });
      await _writeCursorIfPossible(
        userId: userId,
        entityType: 'space',
        remoteRows: remoteSpaces,
        fallback: pullStartedAt,
      );

      final remoteMembers =
          await _spaceClient.fetchMembersSince(spaceMemberSinceDate);
      final memberUpserts =
          remoteMembers.map(spaceMemberFromRemote).toList(growable: false);
      await _db.transaction(
        () => _db.spaceDao.upsertAllMembers(memberUpserts),
      );
      await _writeCursorIfPossible(
        userId: userId,
        entityType: 'space_member',
        remoteRows: remoteMembers,
        fallback: pullStartedAt,
      );

      final remoteSharedTasks =
          await _sharedTaskClient.fetchSince(sharedTaskSinceDate);
      final sharedTaskUpserts =
          remoteSharedTasks.map(sharedTaskFromRemote).toList(growable: false);
      await _db.transaction(
        () => _db.sharedTaskDao.upsertAllTasks(sharedTaskUpserts),
      );
      await _writeCursorIfPossible(
        userId: userId,
        entityType: 'shared_task',
        remoteRows: remoteSharedTasks,
        fallback: pullStartedAt,
      );

      if (userId != null) {
        final remoteReceipts =
            await _sharedTaskClient.fetchReceiptsForUser(userId);
        final receiptUpserts =
            remoteReceipts.map(sharedTaskReceiptFromRemote).toList(
                  growable: false,
                );
        await _db.transaction(
          () => _db.sharedTaskDao.upsertAllReceipts(receiptUpserts),
        );
      }

      final remoteUpdateEvents =
          await _sharedTaskClient.fetchUpdateEventsSince(updateEventSinceDate);
      final updateEventUpserts =
          remoteUpdateEvents.map(sharedTaskUpdateEventFromRemote).toList(
                growable: false,
              );
      await _db.transaction(
        () => _db.sharedTaskDao.upsertAllUpdateEvents(updateEventUpserts),
      );
      await _writeCursorIfPossible(
        userId: userId,
        entityType: 'shared_task_update_event',
        remoteRows: remoteUpdateEvents,
        fallback: pullStartedAt,
        updatedAtField: 'created_at',
      );

      final remoteSpaceTaskTemplates =
          await _spaceTaskTemplateClient.fetchSince(spaceTaskTemplateSinceDate);
      final templateIds = remoteSpaceTaskTemplates
          .map((row) => row['id'] as String)
          .toList(growable: false);
      final localTemplates =
          await _db.spaceTaskTemplateDao.getByIds(templateIds);
      final localTemplatesById = {
        for (final template in localTemplates) template.id: template,
      };
      final pendingTemplateIds = {
        for (final op in await _db.syncOperationDao.getOutstanding())
          if (op.entityType == 'space_task_template') op.entityId,
      };
      final templateUpserts = <LocalSpaceTaskTemplatesCompanion>[];
      final templateDeletes = <String>[];
      for (final remote in remoteSpaceTaskTemplates) {
        final id = remote['id'] as String;
        if (pendingTemplateIds.contains(id)) continue;
        final local = localTemplatesById[id];
        final remoteUpdatedAt = remote['updated_at'] as String;
        if (local != null &&
            !_conflictResolver.remoteWins(
              local: {'updated_at': local.updatedAt.toIso8601String()},
              remote: {'updated_at': remoteUpdatedAt},
            )) {
          continue;
        }
        if (remote['deleted_at'] != null) {
          if (local != null) templateDeletes.add(id);
        } else {
          templateUpserts.add(spaceTaskTemplateFromRemote(remote));
        }
      }
      await _db.transaction(() async {
        await _db.spaceTaskTemplateDao.upsertAll(templateUpserts);
        await _db.spaceTaskTemplateDao.deleteByIds(templateDeletes);
      });
      await _writeCursorIfPossible(
        userId: userId,
        entityType: 'space_task_template',
        remoteRows: remoteSpaceTaskTemplates,
        fallback: pullStartedAt,
      );
    } finally {
      _isPulling = false;
      _setStatus(const SyncRuntimeStatus.idle());
    }
  }

  DateTime _resolveSince({
    required DateTime? explicitSince,
    required String? userId,
    required String entityType,
  }) {
    if (explicitSince != null) {
      return explicitSince;
    }
    if (userId != null) {
      final stored = _cursorStore.readCursor(
        userId: userId,
        entityType: entityType,
      );
      if (stored != null) {
        return stored;
      }
    }
    return DateTime.fromMillisecondsSinceEpoch(SyncEngine._epoch);
  }

  Future<void> _writeCursorIfPossible({
    required String? userId,
    required String entityType,
    required List<Map<String, dynamic>> remoteRows,
    required DateTime fallback,
    String updatedAtField = 'updated_at',
  }) async {
    if (userId == null) {
      return;
    }
    DateTime? maxUpdatedAt;
    for (final row in remoteRows) {
      final raw = row[updatedAtField];
      if (raw is! String) {
        continue;
      }
      final parsed = DateTime.parse(raw);
      if (maxUpdatedAt == null || parsed.isAfter(maxUpdatedAt)) {
        maxUpdatedAt = parsed;
      }
    }
    await _cursorStore.writeCursor(
      userId: userId,
      entityType: entityType,
      value: maxUpdatedAt ?? fallback,
    );
  }

  LocalTasksCompanion _taskFromRemote(Map<String, dynamic> r) {
    return LocalTasksCompanion(
      id: Value(r['id'] as String),
      userId: Value(r['user_id'] as String),
      title: Value(r['title'] as String),
      dueAt: Value(_parseRemoteDate(r['due_at']) ?? DateTime.now()),
      courseId: Value(r['course_id'] as String?),
      courseName: const Value(''),
      isImportant: Value(r['is_important'] as bool? ?? false),
      isCompleted: Value(r['status'] == 'completed'),
      status: Value(r['status'] as String? ?? 'pending'),
      completedAt: Value(_parseRemoteDate(r['completed_at'])),
      note: Value(r['note'] as String?),
      sourceId: Value(r['source_id'] as String?),
      sharedTaskId: Value(r['shared_task_id'] as String?),
      spaceId: Value(r['space_id'] as String?),
      recurrenceRule: Value(_remoteJsonText(r['recurrence_rule'])),
      recurrenceSourceTaskId: Value(r['recurrence_source_task_id'] as String?),
      checklistItems: Value(
        taskChecklistItemsToText(
          taskChecklistItemsFromJson(r['checklist_items']),
        ),
      ),
      deletedAt: Value(_parseRemoteDate(r['deleted_at'])),
      createdAt: Value(_parseRemoteDate(r['created_at']) ?? DateTime.now()),
      updatedAt: Value(_parseRemoteDate(r['updated_at']) ?? DateTime.now()),
    );
  }

  String? _remoteJsonText(Object? value) {
    if (value == null) return null;
    if (value is String) return value;
    return jsonEncode(value);
  }

  LocalCoursesCompanion _courseFromRemote(Map<String, dynamic> r) {
    return LocalCoursesCompanion(
      id: Value(r['id'] as String),
      userId: Value(r['user_id'] as String),
      name: Value(r['name'] as String),
      colorHex: Value(r['color'] as String? ?? '#5D5FEF'),
      deletedAt: Value(_parseRemoteDate(r['deleted_at'])),
      createdAt: Value(_parseRemoteDate(r['created_at']) ?? DateTime.now()),
      updatedAt: Value(_parseRemoteDate(r['updated_at']) ?? DateTime.now()),
    );
  }

  Future<void> _hydrateTaskCourseNames(
    List<Map<String, dynamic>> remoteTasks,
  ) async {
    final courseIds =
        remoteTasks.map((row) => row['course_id']).whereType<String>().toSet();
    if (courseIds.isEmpty) return;
    final courses = await _db.courseDao.getByIds(courseIds);
    final namesById = {
      for (final course in courses) course.id: course.name,
    };
    await _db.taskDao.updateCourseNamesByCourseId(namesById);
  }
}
