import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/models/course.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/models/shared_task.dart';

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
    title: '提交物理实验报告',
    courseName: '物理',
    dueAt: _at(-1, 23, 59),
    isImportant: true,
    note: '提交到教学系统，文件名按课程要求命名。',
    sourceText: '物理实验通知：所有同学需在周五晚前提交实验报告，逾期不收。',
  ),
  Task(
    id: 't2',
    title: '高数测验 4',
    courseName: '数学',
    dueAt: _at(-1, 10, 0),
    isImportant: true,
  ),
  Task(
    id: 't3',
    title: 'UI 设计小组讨论',
    courseName: '设计',
    dueAt: _at(0, 14, 0),
    isImportant: true,
  ),
  Task(
    id: 't4',
    title: '购买展示海报板',
    courseName: '个人',
    dueAt: _at(0, 17, 0),
    isImportant: false,
  ),
  Task(
    id: 't5',
    title: '阅读热力学第 5 章',
    courseName: '物理',
    dueAt: _at(0, 21, 0),
    isImportant: false,
  ),
  Task(
    id: 't6',
    title: '购买毕业礼袍',
    courseName: '个人',
    dueAt: _at(1, 18, 0),
    isImportant: true,
  ),
  Task(
    id: 't7',
    title: '复习课堂笔记',
    courseName: 'CS101',
    dueAt: _at(-2, 23, 59),
    isCompleted: true,
  ),
  Task(
    id: 't8',
    title: '给老师发邮件',
    courseName: '通用',
    dueAt: _at(-3, 17, 0),
    isCompleted: true,
  ),
];

final List<Course> mockCourses = [
  Course(
    id: 'c1',
    name: '高等数学',
    color: const Color(0xFF5D5FEF),
    activeTaskCount: 4,
  ),
  Course(
    id: 'c2',
    name: '大学物理 II',
    color: Colors.pinkAccent,
    activeTaskCount: 7,
  ),
  Course(
    id: 'c3',
    name: '数据结构',
    color: Colors.teal,
    activeTaskCount: 2,
  ),
  Course(
    id: 'c4',
    name: '英语写作',
    color: Colors.orange,
    activeTaskCount: 0,
  ),
  Course(
    id: 'c5',
    name: '艺术史',
    color: Colors.deepPurpleAccent,
    activeTaskCount: 1,
  ),
  Course(
    id: 'c6',
    name: '体育',
    color: Colors.blueGrey,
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
