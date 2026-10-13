import 'dart:convert';

import 'package:allflow/core/providers/database_provider.dart';
import 'package:allflow/core/providers/shared_preferences_provider.dart';
import 'package:allflow/features/spaces/data/space_task_template_repository.dart';
import 'package:allflow/models/space_task_template.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final spaceTaskTemplateRepositoryProvider =
    Provider<SpaceTaskTemplateRepository>((ref) {
  return SpaceTaskTemplateRepository(ref.watch(appDatabaseProvider));
});

final sharedSpaceTaskTemplatesProvider = StreamProvider.autoDispose
    .family<List<SpaceTaskTemplate>, String>((ref, spaceId) {
  return ref.watch(spaceTaskTemplateRepositoryProvider).watchBySpace(spaceId);
});

final spaceTaskTemplatesProvider =
    NotifierProvider<SpaceTaskTemplatesNotifier, List<SpaceTaskTemplate>>(
  SpaceTaskTemplatesNotifier.new,
  dependencies: [sharedPreferencesProvider],
);

class SpaceTaskTemplatesNotifier extends Notifier<List<SpaceTaskTemplate>> {
  static const storageKey = 'spaces.task_templates.v1';

  static const _builtIns = <SpaceTaskTemplate>[
    SpaceTaskTemplate(
      id: 'coursework',
      name: '课程作业',
      title: '课程作业',
      note: '完成要求：\n提交方式：',
      isImportant: true,
      daysFromNow: 7,
      hour: 23,
      minute: 59,
      isBuiltIn: true,
    ),
    SpaceTaskTemplate(
      id: 'team-meeting',
      name: '小组周会',
      title: '小组周会',
      note: '会议议题：\n需要准备：',
      isImportant: false,
      daysFromNow: 1,
      hour: 10,
      minute: 0,
      isBuiltIn: true,
    ),
    SpaceTaskTemplate(
      id: 'household-duty',
      name: '家务轮值',
      title: '本周轮值',
      note: '轮值事项：\n交接给：',
      isImportant: false,
      daysFromNow: 1,
      hour: 20,
      minute: 0,
      isBuiltIn: true,
    ),
  ];

  @override
  List<SpaceTaskTemplate> build() {
    final raw = ref.watch(sharedPreferencesProvider).getString(storageKey);
    if (raw == null || raw.isEmpty) return _builtIns;
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      final custom = decoded
          .whereType<Map<String, dynamic>>()
          .map(SpaceTaskTemplate.fromJson)
          .toList(growable: false);
      return [..._builtIns, ...custom];
    } on FormatException {
      return _builtIns;
    } on TypeError {
      return _builtIns;
    }
  }

  Future<SpaceTaskTemplate> saveTemplate({
    required String name,
    required String title,
    required String note,
    required bool isImportant,
    required DateTime dueAt,
  }) async {
    final trimmedName = name.trim();
    final trimmedTitle = title.trim();
    if (trimmedName.isEmpty || trimmedTitle.isEmpty) {
      throw ArgumentError('模板名称和任务标题不能为空');
    }
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    final dueDate = DateTime(dueAt.year, dueAt.month, dueAt.day);
    final daysFromNow =
        dueDate.difference(todayDate).inDays.clamp(0, 3650).toInt();
    final template = SpaceTaskTemplate(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: trimmedName,
      title: trimmedTitle,
      note: note,
      isImportant: isImportant,
      daysFromNow: daysFromNow,
      hour: dueAt.hour,
      minute: dueAt.minute,
    );
    final custom = [
      for (final item in state)
        if (!item.isBuiltIn && item.name != trimmedName) item,
      template,
    ];
    await _persist(custom);
    state = [..._builtIns, ...custom];
    return template;
  }

  Future<void> removeTemplate(String id) async {
    final custom = state
        .where((template) => !template.isBuiltIn && template.id != id)
        .toList(growable: false);
    await _persist(custom);
    state = [..._builtIns, ...custom];
  }

  Future<void> _persist(List<SpaceTaskTemplate> custom) {
    return ref.read(sharedPreferencesProvider).setString(
          storageKey,
          jsonEncode(custom.map((template) => template.toJson()).toList()),
        );
  }
}
