import 'package:flutter/material.dart';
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
    title: 'Submit Physics Lab Report',
    courseName: 'Physics',
    dueAt: _at(-1, 23, 59),
    isImportant: true,
    note: 'Submit to Learning Management System. File name as required.',
    sourceText:
        'Physics Lab: All students must submit the experiment report by Friday night. No late submissions.',
  ),
  Task(
    id: 't2',
    title: 'Pre-calc Quiz 4',
    courseName: 'Math',
    dueAt: _at(-1, 10, 0),
    isImportant: true,
  ),
  Task(
    id: 't3',
    title: 'Group Meeting: UI Design',
    courseName: 'Design',
    dueAt: _at(0, 14, 0),
    isImportant: true,
  ),
  Task(
    id: 't4',
    title: 'Buy poster board',
    courseName: 'Personal',
    dueAt: _at(0, 17, 0),
    isImportant: false,
  ),
  Task(
    id: 't5',
    title: 'Read Chapter 5: Thermodynamics',
    courseName: 'Physics',
    dueAt: _at(0, 21, 0),
    isImportant: false,
  ),
  Task(
    id: 't6',
    title: 'Buy Graduation Gown',
    courseName: 'Personal',
    dueAt: _at(1, 18, 0),
    isImportant: true,
  ),
  Task(
    id: 't7',
    title: 'Review Lecture Notes',
    courseName: 'CS101',
    dueAt: _at(-2, 23, 59),
    isCompleted: true,
  ),
  Task(
    id: 't8',
    title: 'Email Professor',
    courseName: 'General',
    dueAt: _at(-3, 17, 0),
    isCompleted: true,
  ),
];

final List<Course> mockCourses = [
  Course(
    id: 'c1',
    name: 'Advanced Mathematics',
    color: const Color(0xFF5D5FEF),
    activeTaskCount: 4,
  ),
  Course(
    id: 'c2',
    name: 'University Physics II',
    color: Colors.pinkAccent,
    activeTaskCount: 7,
  ),
  Course(
    id: 'c3',
    name: 'Data Structures',
    color: Colors.teal,
    activeTaskCount: 2,
  ),
  Course(
    id: 'c4',
    name: 'English Composition',
    color: Colors.orange,
    activeTaskCount: 0,
  ),
  Course(
    id: 'c5',
    name: 'History of Art',
    color: Colors.deepPurpleAccent,
    activeTaskCount: 1,
  ),
  Course(
    id: 'c6',
    name: 'Physical Education',
    color: Colors.blueGrey,
    activeTaskCount: 0,
  ),
];

final List<Space> mockSpaces = [
  Space(id: 's1', name: 'CS 2024 - Class A', type: 'class', memberCount: 42),
  Space(
    id: 's2',
    name: 'UI/UX Design Group',
    type: 'group',
    memberCount: 5,
  ),
];

final List<SharedTask> mockSharedTasks = [
  SharedTask(
    id: 'st1',
    title: 'Submit Physics Lab Report #4',
    spaceName: 'CS 2024 - Class A',
    dueAt: _at(0, 23, 59),
    pulledCount: 12,
    isImportant: true,
    postedBy: 'Li Wei',
  ),
  SharedTask(
    id: 'st2',
    title: 'Group Project: User Research Synthesis',
    spaceName: 'UI/UX Design Group',
    dueAt: _at(1, 18, 0),
    pulledCount: 3,
    isImportant: false,
    postedBy: 'Sarah J.',
  ),
  SharedTask(
    id: 'st3',
    title: 'Quiz 2: Data Structures & Algorithms',
    spaceName: 'CS 2024 - Class A',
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
  final hm =
      '${dueAt.hour.toString().padLeft(2, '0')}:${dueAt.minute.toString().padLeft(2, '0')}';

  if (diff == -1) return 'Yesterday, $hm';
  if (diff == 0) return 'Today, $hm';
  if (diff == 1) return 'Tomorrow, $hm';

  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${months[dueAt.month - 1]} ${dueAt.day}, $hm';
}

String formatTimeOnly(DateTime dueAt) {
  final hour = dueAt.hour;
  final minute = dueAt.minute.toString().padLeft(2, '0');
  if (hour == 0) return '12:$minute AM';
  if (hour == 12) return '12:$minute PM';
  if (hour > 12) return '${hour - 12}:$minute PM';
  return '$hour:$minute AM';
}

String formatSharedDue(DateTime dueAt) {
  final today = DateTime(
    DateTime.now().year,
    DateTime.now().month,
    DateTime.now().day,
  );
  final dueDay = DateTime(dueAt.year, dueAt.month, dueAt.day);
  final diff = dueDay.difference(today).inDays;
  final hour = dueAt.hour;
  final minute = dueAt.minute.toString().padLeft(2, '0');
  final hm = hour == 0
      ? '12:$minute AM'
      : hour == 12
          ? '12:$minute PM'
          : hour > 12
              ? '${hour - 12}:$minute PM'
              : '$hour:$minute AM';

  if (diff == 0) return 'Today, $hm';
  if (diff == 1) return 'Tomorrow, $hm';

  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${months[dueAt.month - 1]} ${dueAt.day}';
}
