part of 'shared_task_repository.dart';

extension SharedTaskRepositoryReads on SharedTaskRepository {
  Future<List<SharedTask>> getVisible({required String userId}) async {
    final tasks = await _dao.getAll();
    final receipts = await _dao.getReceiptsByUser(userId);
    return _filterAccessibleTasks(
      _visibleTasks(tasks: tasks, receipts: receipts),
      userId: userId,
    );
  }

  Stream<List<SharedTask>> watchVisible({required String userId}) {
    return _watchForUser(
      userId: userId,
      project: _visibleTasks,
    ).asyncMap((tasks) => _filterAccessibleTasks(tasks, userId: userId));
  }

  Future<List<SharedTask>> getIgnored({required String userId}) async {
    final tasks = await _dao.getAll();
    final receipts = await _dao.getReceiptsByUser(userId);
    return _filterAccessibleTasks(
      _ignoredTasks(tasks: tasks, receipts: receipts),
      userId: userId,
    );
  }

  Stream<List<SharedTask>> watchIgnored({required String userId}) {
    return _watchForUser(
      userId: userId,
      project: _ignoredTasks,
    ).asyncMap((tasks) => _filterAccessibleTasks(tasks, userId: userId));
  }

  Future<List<SharedTask>> getVisibleBySpace({
    required String spaceId,
    required String userId,
  }) async {
    final tasks = await _dao.getBySpaceId(spaceId);
    final receipts = await _dao.getReceiptsByUser(userId);
    return _filterAccessibleTasks(
      _visibleTasks(tasks: tasks, receipts: receipts),
      userId: userId,
    );
  }

  Stream<List<SharedTask>> watchVisibleBySpace({
    required String spaceId,
    required String userId,
  }) {
    return _watchForUser(
      userId: userId,
      spaceId: spaceId,
      project: _visibleTasks,
    ).asyncMap((tasks) => _filterAccessibleTasks(tasks, userId: userId));
  }

  Future<List<SharedTask>> getIgnoredBySpace({
    required String spaceId,
    required String userId,
  }) async {
    final tasks = await _dao.getBySpaceId(spaceId);
    final receipts = await _dao.getReceiptsByUser(userId);
    return _filterAccessibleTasks(
      _ignoredTasks(tasks: tasks, receipts: receipts),
      userId: userId,
    );
  }

  Stream<List<SharedTask>> watchIgnoredBySpace({
    required String spaceId,
    required String userId,
  }) {
    return _watchForUser(
      userId: userId,
      spaceId: spaceId,
      project: _ignoredTasks,
    ).asyncMap((tasks) => _filterAccessibleTasks(tasks, userId: userId));
  }

  List<SharedTask> _visibleTasks({
    required List<LocalSharedTask> tasks,
    required List<LocalSharedTaskReceipt> receipts,
  }) {
    final hiddenIds = receipts
        .where((receipt) => receipt.status != 'pending')
        .map((receipt) => receipt.sharedTaskId)
        .toSet();
    return tasks
        .where((task) => !hiddenIds.contains(task.id))
        .map(localSharedTaskToModel)
        .toList();
  }

  List<SharedTask> _ignoredTasks({
    required List<LocalSharedTask> tasks,
    required List<LocalSharedTaskReceipt> receipts,
  }) {
    final ignoredIds = receipts
        .where((receipt) => receipt.status == 'ignored')
        .map((receipt) => receipt.sharedTaskId)
        .toSet();
    return tasks
        .where((task) => ignoredIds.contains(task.id))
        .map(localSharedTaskToModel)
        .toList();
  }

  Stream<List<SharedTask>> _watchForUser({
    required String userId,
    String? spaceId,
    required List<SharedTask> Function({
      required List<LocalSharedTask> tasks,
      required List<LocalSharedTaskReceipt> receipts,
    }) project,
  }) {
    late List<LocalSharedTask> latestTasks;
    late List<LocalSharedTaskReceipt> latestReceipts;
    var hasTasks = false;
    var hasReceipts = false;

    final controller = StreamController<List<SharedTask>>();
    late StreamSubscription<List<LocalSharedTask>> taskSub;
    late StreamSubscription<List<LocalSharedTaskReceipt>> receiptSub;

    void emitIfReady() {
      if (!hasTasks || !hasReceipts) return;
      controller.add(
        project(
          tasks: latestTasks,
          receipts: latestReceipts,
        ),
      );
    }

    controller.onListen = () {
      final taskStream =
          spaceId == null ? _dao.watchAll() : _dao.watchBySpaceId(spaceId);
      taskSub = taskStream.listen(
        (tasks) {
          latestTasks = tasks;
          hasTasks = true;
          emitIfReady();
        },
        onError: controller.addError,
      );
      receiptSub = _dao.watchReceiptsByUser(userId).listen(
        (receipts) {
          latestReceipts = receipts;
          hasReceipts = true;
          emitIfReady();
        },
        onError: controller.addError,
      );
    };
    controller.onCancel = () async {
      await taskSub.cancel();
      await receiptSub.cancel();
    };

    return controller.stream;
  }

  Future<List<SharedTask>> _filterAccessibleTasks(
    List<SharedTask> tasks, {
    required String userId,
  }) async {
    if (tasks.isEmpty) return const [];
    final taskSpaceIds = tasks.map((task) => task.spaceId).toSet();
    final spaces = await _db.spaceDao.getAll();
    final spacesById = {
      for (final space in spaces)
        if (taskSpaceIds.contains(space.id)) space.id: space,
    };
    final activeMemberships = await _db.spaceDao.getActiveMembers();
    final activeSpaceIdsForUser = {
      for (final member in activeMemberships)
        if (member.userId == userId) member.spaceId,
    };
    final visible = <SharedTask>[];
    for (final task in tasks) {
      final space = spacesById[task.spaceId];
      if (space == null) continue;
      if (space.ownerId == userId) {
        visible.add(task);
        continue;
      }
      if (activeSpaceIdsForUser.contains(task.spaceId)) {
        visible.add(task);
      }
    }
    return visible;
  }
}
