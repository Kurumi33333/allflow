import 'package:intl/intl.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/models/course.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/models/shared_task.dart';

const String _mockUserId = 'mock_user';

final DateTime _today = DateTime(
  DateTime.now().year,
  DateTime.now().month,
  DateTime.now().day,
);

DateTime _at(int dayOffset, int hour, int minute) {
  final d = _today.add(Duration(days: dayOffset));
  return DateTime(d.year, d.month, d.day, hour, minute);
}

final List<Task> mockTasks = [
  Task(
    id: 't1',
    userId: _mockUserId,
    title: '提交物理实验报告',
    courseName: '物理',
    dueAt: _at(-1, 23, 59),
    isImportant: true,
    status: TaskStatus.overdue,
    note: '提交到教学系统，文件名按课程要求命名。',
    sourceText: '物理实验通知：所有同学需在周五晚前提交实验报告，逾期不收。',
  ),
  Task(
    id: 't2',
    userId: _mockUserId,
    title: '高数测验 4',
    courseName: '数学',
    dueAt: _at(-1, 10, 0),
    isImportant: true,
    status: TaskStatus.overdue,
  ),
  Task(
    id: 't3',
    userId: _mockUserId,
    title: 'UI 设计小组讨论',
    courseName: '设计',
    dueAt: _at(0, 14, 0),
    isImportant: true,
  ),
  Task(
    id: 't4',
    userId: _mockUserId,
    title: '购买展示海报板',
    courseName: '个人',
    dueAt: _at(0, 17, 0),
  ),
  Task(
    id: 't5',
    userId: _mockUserId,
    title: '阅读热力学第 5 章',
    courseName: '物理',
    dueAt: _at(0, 21, 0),
  ),
  Task(
    id: 't6',
    userId: _mockUserId,
    title: '购买毕业礼袍',
    courseName: '个人',
    dueAt: _at(1, 18, 0),
    isImportant: true,
  ),
  Task(
    id: 't7',
    userId: _mockUserId,
    title: '复习课堂笔记',
    courseName: 'CS101',
    dueAt: _at(-2, 23, 59),
    isCompleted: true,
    status: TaskStatus.completed,
    completedAt: _at(-2, 23, 0),
  ),
  Task(
    id: 't8',
    userId: _mockUserId,
    title: '给老师发邮件',
    courseName: '通用',
    dueAt: _at(-3, 17, 0),
    isCompleted: true,
    status: TaskStatus.completed,
    completedAt: _at(-3, 16, 0),
  ),
];

final List<Course> mockCourses = [
  Course(
    id: 'c1',
    userId: _mockUserId,
    name: '高等数学',
    colorHex: '#5D5FEF',
    activeTaskCount: 4,
  ),
  Course(
    id: 'c2',
    userId: _mockUserId,
    name: '大学物理 II',
    colorHex: '#FF4081',
    activeTaskCount: 7,
  ),
  Course(
    id: 'c3',
    userId: _mockUserId,
    name: '数据结构',
    colorHex: '#009688',
    activeTaskCount: 2,
  ),
  Course(
    id: 'c4',
    userId: _mockUserId,
    name: '英语写作',
    colorHex: '#FF9800',
    activeTaskCount: 0,
  ),
  Course(
    id: 'c5',
    userId: _mockUserId,
    name: '艺术史',
    colorHex: '#7C4DFF',
    activeTaskCount: 1,
  ),
  Course(
    id: 'c6',
    userId: _mockUserId,
    name: '体育',
    colorHex: '#607D8B',
    activeTaskCount: 0,
  ),
];

final List<Space> mockSpaces = [
  Space(id: 's1', name: '2024 级计算机 A 班', type: 'class', memberCount: 42),
  Space(
    id: 's2',
    name: 'UI/UX 设计小组',
    type: 'group',
    memberCount: 5,
  ),
];

final List<SharedTask> mockSharedTasks = [
  SharedTask(
    id: 'st1',
    title: '提交第 4 次物理实验报告',
    spaceId: 's1',
    spaceName: '2024 级计算机 A 班',
    dueAt: _at(0, 23, 59),
    pulledCount: 12,
    isImportant: true,
    createdBy: 'user_liwei',
    postedBy: 'Li Wei',
  ),
  SharedTask(
    id: 'st2',
    title: '小组项目：用户调研总结',
    spaceId: 's2',
    spaceName: 'UI/UX 设计小组',
    dueAt: _at(1, 18, 0),
    pulledCount: 3,
    isImportant: false,
    createdBy: 'user_sarah',
    postedBy: 'Sarah J.',
  ),
  SharedTask(
    id: 'st3',
    title: '数据结构与算法测验 2',
    spaceId: 's1',
    spaceName: '2024 级计算机 A 班',
    dueAt: DateTime(_today.year, 10, 24, 10, 0),
    pulledCount: 8,
    isImportant: true,
    createdBy: 'user_sarah',
    postedBy: 'Sarah J.',
  ),
];

String formatTaskSubtitle(DateTime dueAt) {
  final today = DateTime(
    DateTime.now().year,
    DateTime.now().month,
    DateTime.now().day,
  );
  final dueDay = DateTime(dueAt.year, dueAt.month, dueAt.day);
  final diff = dueDay.difference(today).inDays;
  final hm = DateFormat('HH:mm', 'zh_CN').format(dueAt);

  if (diff == -1) return '昨天 $hm';
  if (diff == 0) return '今天 $hm';
  if (diff == 1) return '明天 $hm';

  return DateFormat('M月d日 HH:mm', 'zh_CN').format(dueAt);
}

String formatTimeOnly(DateTime dueAt) {
  return DateFormat('HH:mm', 'zh_CN').format(dueAt);
}

String formatSharedDue(DateTime dueAt) {
  final today = DateTime(
    DateTime.now().year,
    DateTime.now().month,
    DateTime.now().day,
  );
  final dueDay = DateTime(dueAt.year, dueAt.month, dueAt.day);
  final diff = dueDay.difference(today).inDays;
  final hm = DateFormat('HH:mm', 'zh_CN').format(dueAt);

  if (diff == 0) return '今天 $hm';
  if (diff == 1) return '明天 $hm';

  return DateFormat('M月d日', 'zh_CN').format(dueAt);
}
