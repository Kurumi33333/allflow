import 'package:allflow/core/auth/current_user.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:drift/drift.dart';

/// 预览模式的假数据：覆盖逾期、今天、未来、已完成、清单、空间与共享任务。
Future<void> seedPreviewData(AppDatabase db, DateTime now) async {
  final today = DateTime(now.year, now.month, now.day);
  DateTime at(int dayOffset, int hour, [int minute = 0]) =>
      today.add(Duration(days: dayOffset, hours: hour, minutes: minute));

  final tasks = <_SeedTask>[
    _SeedTask('高数作业 第三章习题', at(-2, 23, 59), '学习', important: true),
    _SeedTask('提交社团活动报销单', at(-1, 18), '财务'),
    _SeedTask('数据结构实验报告', at(0, 20), '学习',
        important: true, note: '需要附上运行截图和复杂度分析'),
    _SeedTask('晨跑 3 公里', at(0, 7, 30), '健康', completed: true),
    _SeedTask('给导师回邮件确认组会时间', at(0, 16), '工作',
        checklist: '[{"id":"c1","title":"整理本周进展","is_completed":true},'
            '{"id":"c2","title":"附上实验数据","is_completed":false}]'),
    _SeedTask('取快递（菜鸟驿站）', at(0, 21), '生活'),
    _SeedTask('英语四级模拟卷', at(1, 9), '学习'),
    _SeedTask('产品设计课小组汇报', at(1, 14), '学习', important: true),
    _SeedTask('买洗衣液和牙膏', at(2, 19), '购物'),
    _SeedTask('预约体检', at(3, 10), '健康'),
    _SeedTask('订周末回家的高铁票', at(4, 12), '出行'),
    _SeedTask('实习简历第二版', at(5, 22), '工作'),
    _SeedTask('还花呗', at(9, 10), '财务'),
    _SeedTask('期中复习计划', at(12, 20), '学习'),
    _SeedTask('洗车', at(-3, 10), '生活', completed: true),
    _SeedTask('线代小测', at(-4, 10), '学习', completed: true),
  ];

  final userId = currentUserIdOrLocal();
  await db.batch((batch) {
    for (var i = 0; i < tasks.length; i++) {
      final task = tasks[i];
      batch.insert(
        db.localTasks,
        LocalTasksCompanion.insert(
          id: 'preview-task-$i',
          userId: userId,
          title: task.title,
          dueAt: task.dueAt,
          courseName: Value(task.category),
          isImportant: Value(task.important),
          isCompleted: Value(task.completed),
          status: Value(task.completed ? 'completed' : 'pending'),
          completedAt: Value(task.completed ? task.dueAt : null),
          note: Value(task.note),
          checklistItems: Value(task.checklist ?? '[]'),
          createdAt: task.dueAt.subtract(const Duration(days: 3)),
          updatedAt: now,
        ),
      );
    }

    final spaces = [
      ('preview-space-1', '软件工程 2班', 'class', 'SE2026', 42),
      ('preview-space-2', '毕设小组', 'group', 'GRAD88', 4),
    ];
    for (final (id, name, type, code, count) in spaces) {
      batch.insert(
        db.localSpaces,
        LocalSpacesCompanion.insert(
          id: id,
          name: name,
          type: type,
          ownerId: Value(userId),
          inviteCode: Value(code),
          memberCount: Value(count),
          createdAt: at(-30, 9),
          updatedAt: now,
        ),
      );
    }

    final members = [
      ('preview-space-1', userId, 'owner', '我'),
      ('preview-space-1', 'preview-user-2', 'admin', '李同学'),
      ('preview-space-1', 'preview-user-3', 'member', '王同学'),
      ('preview-space-2', userId, 'owner', '我'),
      ('preview-space-2', 'preview-user-2', 'member', '李同学'),
      ('preview-space-2', 'preview-user-4', 'member', '陈同学'),
    ];
    for (var i = 0; i < members.length; i++) {
      final (spaceId, memberId, role, name) = members[i];
      batch.insert(
        db.localSpaceMembers,
        LocalSpaceMembersCompanion.insert(
          id: 'preview-member-$i',
          spaceId: spaceId,
          userId: memberId,
          role: role,
          displayName: Value(name),
          joinedAt: at(-30, 9),
        ),
      );
    }

    final sharedTasks = [
      ('preview-space-1', '软件工程大作业 需求文档', at(2, 23, 59), true),
      ('preview-space-1', '第 8 周课堂测验', at(5, 10), false),
      ('preview-space-1', '提交实验课签到表', at(-1, 12), false),
      ('preview-space-2', '开题报告初稿', at(6, 18), true),
      ('preview-space-2', '周五组会 PPT', at(3, 15), false),
    ];
    for (var i = 0; i < sharedTasks.length; i++) {
      final (spaceId, title, dueAt, important) = sharedTasks[i];
      batch.insert(
        db.localSharedTasks,
        LocalSharedTasksCompanion.insert(
          id: 'preview-shared-$i',
          title: title,
          spaceId: spaceId,
          dueAt: dueAt,
          isImportant: Value(important),
          createdBy: 'preview-user-2',
          postedBy: const Value('李同学'),
          createdAt: dueAt.subtract(const Duration(days: 4)),
          updatedAt: now,
        ),
      );
      batch.insert(
        db.localSharedTaskReceipts,
        LocalSharedTaskReceiptsCompanion.insert(
          id: 'preview-receipt-$i',
          sharedTaskId: 'preview-shared-$i',
          userId: userId,
        ),
      );
    }
  });
}

class _SeedTask {
  const _SeedTask(
    this.title,
    this.dueAt,
    this.category, {
    this.important = false,
    this.completed = false,
    this.note,
    this.checklist,
  });

  final String title;
  final DateTime dueAt;
  final String category;
  final bool important;
  final bool completed;
  final String? note;
  final String? checklist;
}
