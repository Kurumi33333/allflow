// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $LocalTasksTable extends LocalTasks
    with TableInfo<$LocalTasksTable, LocalTask> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalTasksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dueAtMeta = const VerificationMeta('dueAt');
  @override
  late final GeneratedColumn<DateTime> dueAt = GeneratedColumn<DateTime>(
      'due_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _courseIdMeta =
      const VerificationMeta('courseId');
  @override
  late final GeneratedColumn<String> courseId = GeneratedColumn<String>(
      'course_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _courseNameMeta =
      const VerificationMeta('courseName');
  @override
  late final GeneratedColumn<String> courseName = GeneratedColumn<String>(
      'course_name', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _isImportantMeta =
      const VerificationMeta('isImportant');
  @override
  late final GeneratedColumn<bool> isImportant = GeneratedColumn<bool>(
      'is_important', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_important" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _isCompletedMeta =
      const VerificationMeta('isCompleted');
  @override
  late final GeneratedColumn<bool> isCompleted = GeneratedColumn<bool>(
      'is_completed', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_completed" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  static const VerificationMeta _completedAtMeta =
      const VerificationMeta('completedAt');
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
      'completed_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
      'note', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _sourceTextMeta =
      const VerificationMeta('sourceText');
  @override
  late final GeneratedColumn<String> sourceText = GeneratedColumn<String>(
      'source_text', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _sourceIdMeta =
      const VerificationMeta('sourceId');
  @override
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
      'source_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _sharedTaskIdMeta =
      const VerificationMeta('sharedTaskId');
  @override
  late final GeneratedColumn<String> sharedTaskId = GeneratedColumn<String>(
      'shared_task_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _spaceIdMeta =
      const VerificationMeta('spaceId');
  @override
  late final GeneratedColumn<String> spaceId = GeneratedColumn<String>(
      'space_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _recurrenceRuleMeta =
      const VerificationMeta('recurrenceRule');
  @override
  late final GeneratedColumn<String> recurrenceRule = GeneratedColumn<String>(
      'recurrence_rule', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _recurrenceSourceTaskIdMeta =
      const VerificationMeta('recurrenceSourceTaskId');
  @override
  late final GeneratedColumn<String> recurrenceSourceTaskId =
      GeneratedColumn<String>('recurrence_source_task_id', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _checklistItemsMeta =
      const VerificationMeta('checklistItems');
  @override
  late final GeneratedColumn<String> checklistItems = GeneratedColumn<String>(
      'checklist_items', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('[]'));
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        userId,
        title,
        dueAt,
        courseId,
        courseName,
        isImportant,
        isCompleted,
        status,
        completedAt,
        note,
        sourceText,
        sourceId,
        sharedTaskId,
        spaceId,
        recurrenceRule,
        recurrenceSourceTaskId,
        checklistItems,
        deletedAt,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_tasks';
  @override
  VerificationContext validateIntegrity(Insertable<LocalTask> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('due_at')) {
      context.handle(
          _dueAtMeta, dueAt.isAcceptableOrUnknown(data['due_at']!, _dueAtMeta));
    } else if (isInserting) {
      context.missing(_dueAtMeta);
    }
    if (data.containsKey('course_id')) {
      context.handle(_courseIdMeta,
          courseId.isAcceptableOrUnknown(data['course_id']!, _courseIdMeta));
    }
    if (data.containsKey('course_name')) {
      context.handle(
          _courseNameMeta,
          courseName.isAcceptableOrUnknown(
              data['course_name']!, _courseNameMeta));
    }
    if (data.containsKey('is_important')) {
      context.handle(
          _isImportantMeta,
          isImportant.isAcceptableOrUnknown(
              data['is_important']!, _isImportantMeta));
    }
    if (data.containsKey('is_completed')) {
      context.handle(
          _isCompletedMeta,
          isCompleted.isAcceptableOrUnknown(
              data['is_completed']!, _isCompletedMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('completed_at')) {
      context.handle(
          _completedAtMeta,
          completedAt.isAcceptableOrUnknown(
              data['completed_at']!, _completedAtMeta));
    }
    if (data.containsKey('note')) {
      context.handle(
          _noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    if (data.containsKey('source_text')) {
      context.handle(
          _sourceTextMeta,
          sourceText.isAcceptableOrUnknown(
              data['source_text']!, _sourceTextMeta));
    }
    if (data.containsKey('source_id')) {
      context.handle(_sourceIdMeta,
          sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta));
    }
    if (data.containsKey('shared_task_id')) {
      context.handle(
          _sharedTaskIdMeta,
          sharedTaskId.isAcceptableOrUnknown(
              data['shared_task_id']!, _sharedTaskIdMeta));
    }
    if (data.containsKey('space_id')) {
      context.handle(_spaceIdMeta,
          spaceId.isAcceptableOrUnknown(data['space_id']!, _spaceIdMeta));
    }
    if (data.containsKey('recurrence_rule')) {
      context.handle(
          _recurrenceRuleMeta,
          recurrenceRule.isAcceptableOrUnknown(
              data['recurrence_rule']!, _recurrenceRuleMeta));
    }
    if (data.containsKey('recurrence_source_task_id')) {
      context.handle(
          _recurrenceSourceTaskIdMeta,
          recurrenceSourceTaskId.isAcceptableOrUnknown(
              data['recurrence_source_task_id']!, _recurrenceSourceTaskIdMeta));
    }
    if (data.containsKey('checklist_items')) {
      context.handle(
          _checklistItemsMeta,
          checklistItems.isAcceptableOrUnknown(
              data['checklist_items']!, _checklistItemsMeta));
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalTask map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalTask(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      dueAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}due_at'])!,
      courseId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}course_id']),
      courseName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}course_name'])!,
      isImportant: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_important'])!,
      isCompleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_completed'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      completedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}completed_at']),
      note: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}note']),
      sourceText: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}source_text']),
      sourceId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}source_id']),
      sharedTaskId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}shared_task_id']),
      spaceId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}space_id']),
      recurrenceRule: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}recurrence_rule']),
      recurrenceSourceTaskId: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}recurrence_source_task_id']),
      checklistItems: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}checklist_items'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $LocalTasksTable createAlias(String alias) {
    return $LocalTasksTable(attachedDatabase, alias);
  }
}

class LocalTask extends DataClass implements Insertable<LocalTask> {
  final String id;
  final String userId;
  final String title;
  final DateTime dueAt;
  final String? courseId;
  final String courseName;
  final bool isImportant;
  final bool isCompleted;
  final String status;
  final DateTime? completedAt;
  final String? note;
  final String? sourceText;
  final String? sourceId;
  final String? sharedTaskId;
  final String? spaceId;
  final String? recurrenceRule;
  final String? recurrenceSourceTaskId;
  final String checklistItems;
  final DateTime? deletedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  const LocalTask(
      {required this.id,
      required this.userId,
      required this.title,
      required this.dueAt,
      this.courseId,
      required this.courseName,
      required this.isImportant,
      required this.isCompleted,
      required this.status,
      this.completedAt,
      this.note,
      this.sourceText,
      this.sourceId,
      this.sharedTaskId,
      this.spaceId,
      this.recurrenceRule,
      this.recurrenceSourceTaskId,
      required this.checklistItems,
      this.deletedAt,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['title'] = Variable<String>(title);
    map['due_at'] = Variable<DateTime>(dueAt);
    if (!nullToAbsent || courseId != null) {
      map['course_id'] = Variable<String>(courseId);
    }
    map['course_name'] = Variable<String>(courseName);
    map['is_important'] = Variable<bool>(isImportant);
    map['is_completed'] = Variable<bool>(isCompleted);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || sourceText != null) {
      map['source_text'] = Variable<String>(sourceText);
    }
    if (!nullToAbsent || sourceId != null) {
      map['source_id'] = Variable<String>(sourceId);
    }
    if (!nullToAbsent || sharedTaskId != null) {
      map['shared_task_id'] = Variable<String>(sharedTaskId);
    }
    if (!nullToAbsent || spaceId != null) {
      map['space_id'] = Variable<String>(spaceId);
    }
    if (!nullToAbsent || recurrenceRule != null) {
      map['recurrence_rule'] = Variable<String>(recurrenceRule);
    }
    if (!nullToAbsent || recurrenceSourceTaskId != null) {
      map['recurrence_source_task_id'] =
          Variable<String>(recurrenceSourceTaskId);
    }
    map['checklist_items'] = Variable<String>(checklistItems);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  LocalTasksCompanion toCompanion(bool nullToAbsent) {
    return LocalTasksCompanion(
      id: Value(id),
      userId: Value(userId),
      title: Value(title),
      dueAt: Value(dueAt),
      courseId: courseId == null && nullToAbsent
          ? const Value.absent()
          : Value(courseId),
      courseName: Value(courseName),
      isImportant: Value(isImportant),
      isCompleted: Value(isCompleted),
      status: Value(status),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      sourceText: sourceText == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceText),
      sourceId: sourceId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceId),
      sharedTaskId: sharedTaskId == null && nullToAbsent
          ? const Value.absent()
          : Value(sharedTaskId),
      spaceId: spaceId == null && nullToAbsent
          ? const Value.absent()
          : Value(spaceId),
      recurrenceRule: recurrenceRule == null && nullToAbsent
          ? const Value.absent()
          : Value(recurrenceRule),
      recurrenceSourceTaskId: recurrenceSourceTaskId == null && nullToAbsent
          ? const Value.absent()
          : Value(recurrenceSourceTaskId),
      checklistItems: Value(checklistItems),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory LocalTask.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalTask(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      title: serializer.fromJson<String>(json['title']),
      dueAt: serializer.fromJson<DateTime>(json['dueAt']),
      courseId: serializer.fromJson<String?>(json['courseId']),
      courseName: serializer.fromJson<String>(json['courseName']),
      isImportant: serializer.fromJson<bool>(json['isImportant']),
      isCompleted: serializer.fromJson<bool>(json['isCompleted']),
      status: serializer.fromJson<String>(json['status']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
      note: serializer.fromJson<String?>(json['note']),
      sourceText: serializer.fromJson<String?>(json['sourceText']),
      sourceId: serializer.fromJson<String?>(json['sourceId']),
      sharedTaskId: serializer.fromJson<String?>(json['sharedTaskId']),
      spaceId: serializer.fromJson<String?>(json['spaceId']),
      recurrenceRule: serializer.fromJson<String?>(json['recurrenceRule']),
      recurrenceSourceTaskId:
          serializer.fromJson<String?>(json['recurrenceSourceTaskId']),
      checklistItems: serializer.fromJson<String>(json['checklistItems']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'title': serializer.toJson<String>(title),
      'dueAt': serializer.toJson<DateTime>(dueAt),
      'courseId': serializer.toJson<String?>(courseId),
      'courseName': serializer.toJson<String>(courseName),
      'isImportant': serializer.toJson<bool>(isImportant),
      'isCompleted': serializer.toJson<bool>(isCompleted),
      'status': serializer.toJson<String>(status),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
      'note': serializer.toJson<String?>(note),
      'sourceText': serializer.toJson<String?>(sourceText),
      'sourceId': serializer.toJson<String?>(sourceId),
      'sharedTaskId': serializer.toJson<String?>(sharedTaskId),
      'spaceId': serializer.toJson<String?>(spaceId),
      'recurrenceRule': serializer.toJson<String?>(recurrenceRule),
      'recurrenceSourceTaskId':
          serializer.toJson<String?>(recurrenceSourceTaskId),
      'checklistItems': serializer.toJson<String>(checklistItems),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  LocalTask copyWith(
          {String? id,
          String? userId,
          String? title,
          DateTime? dueAt,
          Value<String?> courseId = const Value.absent(),
          String? courseName,
          bool? isImportant,
          bool? isCompleted,
          String? status,
          Value<DateTime?> completedAt = const Value.absent(),
          Value<String?> note = const Value.absent(),
          Value<String?> sourceText = const Value.absent(),
          Value<String?> sourceId = const Value.absent(),
          Value<String?> sharedTaskId = const Value.absent(),
          Value<String?> spaceId = const Value.absent(),
          Value<String?> recurrenceRule = const Value.absent(),
          Value<String?> recurrenceSourceTaskId = const Value.absent(),
          String? checklistItems,
          Value<DateTime?> deletedAt = const Value.absent(),
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      LocalTask(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        title: title ?? this.title,
        dueAt: dueAt ?? this.dueAt,
        courseId: courseId.present ? courseId.value : this.courseId,
        courseName: courseName ?? this.courseName,
        isImportant: isImportant ?? this.isImportant,
        isCompleted: isCompleted ?? this.isCompleted,
        status: status ?? this.status,
        completedAt: completedAt.present ? completedAt.value : this.completedAt,
        note: note.present ? note.value : this.note,
        sourceText: sourceText.present ? sourceText.value : this.sourceText,
        sourceId: sourceId.present ? sourceId.value : this.sourceId,
        sharedTaskId:
            sharedTaskId.present ? sharedTaskId.value : this.sharedTaskId,
        spaceId: spaceId.present ? spaceId.value : this.spaceId,
        recurrenceRule:
            recurrenceRule.present ? recurrenceRule.value : this.recurrenceRule,
        recurrenceSourceTaskId: recurrenceSourceTaskId.present
            ? recurrenceSourceTaskId.value
            : this.recurrenceSourceTaskId,
        checklistItems: checklistItems ?? this.checklistItems,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  LocalTask copyWithCompanion(LocalTasksCompanion data) {
    return LocalTask(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      title: data.title.present ? data.title.value : this.title,
      dueAt: data.dueAt.present ? data.dueAt.value : this.dueAt,
      courseId: data.courseId.present ? data.courseId.value : this.courseId,
      courseName:
          data.courseName.present ? data.courseName.value : this.courseName,
      isImportant:
          data.isImportant.present ? data.isImportant.value : this.isImportant,
      isCompleted:
          data.isCompleted.present ? data.isCompleted.value : this.isCompleted,
      status: data.status.present ? data.status.value : this.status,
      completedAt:
          data.completedAt.present ? data.completedAt.value : this.completedAt,
      note: data.note.present ? data.note.value : this.note,
      sourceText:
          data.sourceText.present ? data.sourceText.value : this.sourceText,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      sharedTaskId: data.sharedTaskId.present
          ? data.sharedTaskId.value
          : this.sharedTaskId,
      spaceId: data.spaceId.present ? data.spaceId.value : this.spaceId,
      recurrenceRule: data.recurrenceRule.present
          ? data.recurrenceRule.value
          : this.recurrenceRule,
      recurrenceSourceTaskId: data.recurrenceSourceTaskId.present
          ? data.recurrenceSourceTaskId.value
          : this.recurrenceSourceTaskId,
      checklistItems: data.checklistItems.present
          ? data.checklistItems.value
          : this.checklistItems,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalTask(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('title: $title, ')
          ..write('dueAt: $dueAt, ')
          ..write('courseId: $courseId, ')
          ..write('courseName: $courseName, ')
          ..write('isImportant: $isImportant, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('status: $status, ')
          ..write('completedAt: $completedAt, ')
          ..write('note: $note, ')
          ..write('sourceText: $sourceText, ')
          ..write('sourceId: $sourceId, ')
          ..write('sharedTaskId: $sharedTaskId, ')
          ..write('spaceId: $spaceId, ')
          ..write('recurrenceRule: $recurrenceRule, ')
          ..write('recurrenceSourceTaskId: $recurrenceSourceTaskId, ')
          ..write('checklistItems: $checklistItems, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
        id,
        userId,
        title,
        dueAt,
        courseId,
        courseName,
        isImportant,
        isCompleted,
        status,
        completedAt,
        note,
        sourceText,
        sourceId,
        sharedTaskId,
        spaceId,
        recurrenceRule,
        recurrenceSourceTaskId,
        checklistItems,
        deletedAt,
        createdAt,
        updatedAt
      ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalTask &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.title == this.title &&
          other.dueAt == this.dueAt &&
          other.courseId == this.courseId &&
          other.courseName == this.courseName &&
          other.isImportant == this.isImportant &&
          other.isCompleted == this.isCompleted &&
          other.status == this.status &&
          other.completedAt == this.completedAt &&
          other.note == this.note &&
          other.sourceText == this.sourceText &&
          other.sourceId == this.sourceId &&
          other.sharedTaskId == this.sharedTaskId &&
          other.spaceId == this.spaceId &&
          other.recurrenceRule == this.recurrenceRule &&
          other.recurrenceSourceTaskId == this.recurrenceSourceTaskId &&
          other.checklistItems == this.checklistItems &&
          other.deletedAt == this.deletedAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class LocalTasksCompanion extends UpdateCompanion<LocalTask> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> title;
  final Value<DateTime> dueAt;
  final Value<String?> courseId;
  final Value<String> courseName;
  final Value<bool> isImportant;
  final Value<bool> isCompleted;
  final Value<String> status;
  final Value<DateTime?> completedAt;
  final Value<String?> note;
  final Value<String?> sourceText;
  final Value<String?> sourceId;
  final Value<String?> sharedTaskId;
  final Value<String?> spaceId;
  final Value<String?> recurrenceRule;
  final Value<String?> recurrenceSourceTaskId;
  final Value<String> checklistItems;
  final Value<DateTime?> deletedAt;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const LocalTasksCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.title = const Value.absent(),
    this.dueAt = const Value.absent(),
    this.courseId = const Value.absent(),
    this.courseName = const Value.absent(),
    this.isImportant = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.status = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.note = const Value.absent(),
    this.sourceText = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.sharedTaskId = const Value.absent(),
    this.spaceId = const Value.absent(),
    this.recurrenceRule = const Value.absent(),
    this.recurrenceSourceTaskId = const Value.absent(),
    this.checklistItems = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalTasksCompanion.insert({
    required String id,
    required String userId,
    required String title,
    required DateTime dueAt,
    this.courseId = const Value.absent(),
    this.courseName = const Value.absent(),
    this.isImportant = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.status = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.note = const Value.absent(),
    this.sourceText = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.sharedTaskId = const Value.absent(),
    this.spaceId = const Value.absent(),
    this.recurrenceRule = const Value.absent(),
    this.recurrenceSourceTaskId = const Value.absent(),
    this.checklistItems = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        userId = Value(userId),
        title = Value(title),
        dueAt = Value(dueAt),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<LocalTask> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? title,
    Expression<DateTime>? dueAt,
    Expression<String>? courseId,
    Expression<String>? courseName,
    Expression<bool>? isImportant,
    Expression<bool>? isCompleted,
    Expression<String>? status,
    Expression<DateTime>? completedAt,
    Expression<String>? note,
    Expression<String>? sourceText,
    Expression<String>? sourceId,
    Expression<String>? sharedTaskId,
    Expression<String>? spaceId,
    Expression<String>? recurrenceRule,
    Expression<String>? recurrenceSourceTaskId,
    Expression<String>? checklistItems,
    Expression<DateTime>? deletedAt,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (title != null) 'title': title,
      if (dueAt != null) 'due_at': dueAt,
      if (courseId != null) 'course_id': courseId,
      if (courseName != null) 'course_name': courseName,
      if (isImportant != null) 'is_important': isImportant,
      if (isCompleted != null) 'is_completed': isCompleted,
      if (status != null) 'status': status,
      if (completedAt != null) 'completed_at': completedAt,
      if (note != null) 'note': note,
      if (sourceText != null) 'source_text': sourceText,
      if (sourceId != null) 'source_id': sourceId,
      if (sharedTaskId != null) 'shared_task_id': sharedTaskId,
      if (spaceId != null) 'space_id': spaceId,
      if (recurrenceRule != null) 'recurrence_rule': recurrenceRule,
      if (recurrenceSourceTaskId != null)
        'recurrence_source_task_id': recurrenceSourceTaskId,
      if (checklistItems != null) 'checklist_items': checklistItems,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalTasksCompanion copyWith(
      {Value<String>? id,
      Value<String>? userId,
      Value<String>? title,
      Value<DateTime>? dueAt,
      Value<String?>? courseId,
      Value<String>? courseName,
      Value<bool>? isImportant,
      Value<bool>? isCompleted,
      Value<String>? status,
      Value<DateTime?>? completedAt,
      Value<String?>? note,
      Value<String?>? sourceText,
      Value<String?>? sourceId,
      Value<String?>? sharedTaskId,
      Value<String?>? spaceId,
      Value<String?>? recurrenceRule,
      Value<String?>? recurrenceSourceTaskId,
      Value<String>? checklistItems,
      Value<DateTime?>? deletedAt,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return LocalTasksCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      dueAt: dueAt ?? this.dueAt,
      courseId: courseId ?? this.courseId,
      courseName: courseName ?? this.courseName,
      isImportant: isImportant ?? this.isImportant,
      isCompleted: isCompleted ?? this.isCompleted,
      status: status ?? this.status,
      completedAt: completedAt ?? this.completedAt,
      note: note ?? this.note,
      sourceText: sourceText ?? this.sourceText,
      sourceId: sourceId ?? this.sourceId,
      sharedTaskId: sharedTaskId ?? this.sharedTaskId,
      spaceId: spaceId ?? this.spaceId,
      recurrenceRule: recurrenceRule ?? this.recurrenceRule,
      recurrenceSourceTaskId:
          recurrenceSourceTaskId ?? this.recurrenceSourceTaskId,
      checklistItems: checklistItems ?? this.checklistItems,
      deletedAt: deletedAt ?? this.deletedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (dueAt.present) {
      map['due_at'] = Variable<DateTime>(dueAt.value);
    }
    if (courseId.present) {
      map['course_id'] = Variable<String>(courseId.value);
    }
    if (courseName.present) {
      map['course_name'] = Variable<String>(courseName.value);
    }
    if (isImportant.present) {
      map['is_important'] = Variable<bool>(isImportant.value);
    }
    if (isCompleted.present) {
      map['is_completed'] = Variable<bool>(isCompleted.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (sourceText.present) {
      map['source_text'] = Variable<String>(sourceText.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (sharedTaskId.present) {
      map['shared_task_id'] = Variable<String>(sharedTaskId.value);
    }
    if (spaceId.present) {
      map['space_id'] = Variable<String>(spaceId.value);
    }
    if (recurrenceRule.present) {
      map['recurrence_rule'] = Variable<String>(recurrenceRule.value);
    }
    if (recurrenceSourceTaskId.present) {
      map['recurrence_source_task_id'] =
          Variable<String>(recurrenceSourceTaskId.value);
    }
    if (checklistItems.present) {
      map['checklist_items'] = Variable<String>(checklistItems.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalTasksCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('title: $title, ')
          ..write('dueAt: $dueAt, ')
          ..write('courseId: $courseId, ')
          ..write('courseName: $courseName, ')
          ..write('isImportant: $isImportant, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('status: $status, ')
          ..write('completedAt: $completedAt, ')
          ..write('note: $note, ')
          ..write('sourceText: $sourceText, ')
          ..write('sourceId: $sourceId, ')
          ..write('sharedTaskId: $sharedTaskId, ')
          ..write('spaceId: $spaceId, ')
          ..write('recurrenceRule: $recurrenceRule, ')
          ..write('recurrenceSourceTaskId: $recurrenceSourceTaskId, ')
          ..write('checklistItems: $checklistItems, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalCoursesTable extends LocalCourses
    with TableInfo<$LocalCoursesTable, LocalCourse> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalCoursesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _colorHexMeta =
      const VerificationMeta('colorHex');
  @override
  late final GeneratedColumn<String> colorHex = GeneratedColumn<String>(
      'color_hex', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _activeTaskCountMeta =
      const VerificationMeta('activeTaskCount');
  @override
  late final GeneratedColumn<int> activeTaskCount = GeneratedColumn<int>(
      'active_task_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        userId,
        name,
        colorHex,
        activeTaskCount,
        deletedAt,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_courses';
  @override
  VerificationContext validateIntegrity(Insertable<LocalCourse> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('color_hex')) {
      context.handle(_colorHexMeta,
          colorHex.isAcceptableOrUnknown(data['color_hex']!, _colorHexMeta));
    } else if (isInserting) {
      context.missing(_colorHexMeta);
    }
    if (data.containsKey('active_task_count')) {
      context.handle(
          _activeTaskCountMeta,
          activeTaskCount.isAcceptableOrUnknown(
              data['active_task_count']!, _activeTaskCountMeta));
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalCourse map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalCourse(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      colorHex: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}color_hex'])!,
      activeTaskCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}active_task_count'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $LocalCoursesTable createAlias(String alias) {
    return $LocalCoursesTable(attachedDatabase, alias);
  }
}

class LocalCourse extends DataClass implements Insertable<LocalCourse> {
  final String id;
  final String userId;
  final String name;
  final String colorHex;
  final int activeTaskCount;
  final DateTime? deletedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  const LocalCourse(
      {required this.id,
      required this.userId,
      required this.name,
      required this.colorHex,
      required this.activeTaskCount,
      this.deletedAt,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['name'] = Variable<String>(name);
    map['color_hex'] = Variable<String>(colorHex);
    map['active_task_count'] = Variable<int>(activeTaskCount);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  LocalCoursesCompanion toCompanion(bool nullToAbsent) {
    return LocalCoursesCompanion(
      id: Value(id),
      userId: Value(userId),
      name: Value(name),
      colorHex: Value(colorHex),
      activeTaskCount: Value(activeTaskCount),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory LocalCourse.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalCourse(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      name: serializer.fromJson<String>(json['name']),
      colorHex: serializer.fromJson<String>(json['colorHex']),
      activeTaskCount: serializer.fromJson<int>(json['activeTaskCount']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'name': serializer.toJson<String>(name),
      'colorHex': serializer.toJson<String>(colorHex),
      'activeTaskCount': serializer.toJson<int>(activeTaskCount),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  LocalCourse copyWith(
          {String? id,
          String? userId,
          String? name,
          String? colorHex,
          int? activeTaskCount,
          Value<DateTime?> deletedAt = const Value.absent(),
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      LocalCourse(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        name: name ?? this.name,
        colorHex: colorHex ?? this.colorHex,
        activeTaskCount: activeTaskCount ?? this.activeTaskCount,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  LocalCourse copyWithCompanion(LocalCoursesCompanion data) {
    return LocalCourse(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      name: data.name.present ? data.name.value : this.name,
      colorHex: data.colorHex.present ? data.colorHex.value : this.colorHex,
      activeTaskCount: data.activeTaskCount.present
          ? data.activeTaskCount.value
          : this.activeTaskCount,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalCourse(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('name: $name, ')
          ..write('colorHex: $colorHex, ')
          ..write('activeTaskCount: $activeTaskCount, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, userId, name, colorHex, activeTaskCount,
      deletedAt, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalCourse &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.name == this.name &&
          other.colorHex == this.colorHex &&
          other.activeTaskCount == this.activeTaskCount &&
          other.deletedAt == this.deletedAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class LocalCoursesCompanion extends UpdateCompanion<LocalCourse> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> name;
  final Value<String> colorHex;
  final Value<int> activeTaskCount;
  final Value<DateTime?> deletedAt;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const LocalCoursesCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.name = const Value.absent(),
    this.colorHex = const Value.absent(),
    this.activeTaskCount = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalCoursesCompanion.insert({
    required String id,
    required String userId,
    required String name,
    required String colorHex,
    this.activeTaskCount = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        userId = Value(userId),
        name = Value(name),
        colorHex = Value(colorHex),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<LocalCourse> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? name,
    Expression<String>? colorHex,
    Expression<int>? activeTaskCount,
    Expression<DateTime>? deletedAt,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (name != null) 'name': name,
      if (colorHex != null) 'color_hex': colorHex,
      if (activeTaskCount != null) 'active_task_count': activeTaskCount,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalCoursesCompanion copyWith(
      {Value<String>? id,
      Value<String>? userId,
      Value<String>? name,
      Value<String>? colorHex,
      Value<int>? activeTaskCount,
      Value<DateTime?>? deletedAt,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return LocalCoursesCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      colorHex: colorHex ?? this.colorHex,
      activeTaskCount: activeTaskCount ?? this.activeTaskCount,
      deletedAt: deletedAt ?? this.deletedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (colorHex.present) {
      map['color_hex'] = Variable<String>(colorHex.value);
    }
    if (activeTaskCount.present) {
      map['active_task_count'] = Variable<int>(activeTaskCount.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalCoursesCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('name: $name, ')
          ..write('colorHex: $colorHex, ')
          ..write('activeTaskCount: $activeTaskCount, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalSourcesTable extends LocalSources
    with TableInfo<$LocalSourcesTable, LocalSource> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalSourcesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _sourceTypeMeta =
      const VerificationMeta('sourceType');
  @override
  late final GeneratedColumn<String> sourceType = GeneratedColumn<String>(
      'source_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _rawTextMeta =
      const VerificationMeta('rawText');
  @override
  late final GeneratedColumn<String> rawText = GeneratedColumn<String>(
      'raw_text', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _sourceSummaryMeta =
      const VerificationMeta('sourceSummary');
  @override
  late final GeneratedColumn<String> sourceSummary = GeneratedColumn<String>(
      'source_summary', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _saveRawTextMeta =
      const VerificationMeta('saveRawText');
  @override
  late final GeneratedColumn<bool> saveRawText = GeneratedColumn<bool>(
      'save_raw_text', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("save_raw_text" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, userId, sourceType, rawText, sourceSummary, saveRawText, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_sources';
  @override
  VerificationContext validateIntegrity(Insertable<LocalSource> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('source_type')) {
      context.handle(
          _sourceTypeMeta,
          sourceType.isAcceptableOrUnknown(
              data['source_type']!, _sourceTypeMeta));
    } else if (isInserting) {
      context.missing(_sourceTypeMeta);
    }
    if (data.containsKey('raw_text')) {
      context.handle(_rawTextMeta,
          rawText.isAcceptableOrUnknown(data['raw_text']!, _rawTextMeta));
    }
    if (data.containsKey('source_summary')) {
      context.handle(
          _sourceSummaryMeta,
          sourceSummary.isAcceptableOrUnknown(
              data['source_summary']!, _sourceSummaryMeta));
    }
    if (data.containsKey('save_raw_text')) {
      context.handle(
          _saveRawTextMeta,
          saveRawText.isAcceptableOrUnknown(
              data['save_raw_text']!, _saveRawTextMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalSource map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalSource(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      sourceType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}source_type'])!,
      rawText: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}raw_text']),
      sourceSummary: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}source_summary']),
      saveRawText: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}save_raw_text'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $LocalSourcesTable createAlias(String alias) {
    return $LocalSourcesTable(attachedDatabase, alias);
  }
}

class LocalSource extends DataClass implements Insertable<LocalSource> {
  final String id;
  final String userId;
  final String sourceType;
  final String? rawText;
  final String? sourceSummary;
  final bool saveRawText;
  final DateTime createdAt;
  const LocalSource(
      {required this.id,
      required this.userId,
      required this.sourceType,
      this.rawText,
      this.sourceSummary,
      required this.saveRawText,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['source_type'] = Variable<String>(sourceType);
    if (!nullToAbsent || rawText != null) {
      map['raw_text'] = Variable<String>(rawText);
    }
    if (!nullToAbsent || sourceSummary != null) {
      map['source_summary'] = Variable<String>(sourceSummary);
    }
    map['save_raw_text'] = Variable<bool>(saveRawText);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  LocalSourcesCompanion toCompanion(bool nullToAbsent) {
    return LocalSourcesCompanion(
      id: Value(id),
      userId: Value(userId),
      sourceType: Value(sourceType),
      rawText: rawText == null && nullToAbsent
          ? const Value.absent()
          : Value(rawText),
      sourceSummary: sourceSummary == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceSummary),
      saveRawText: Value(saveRawText),
      createdAt: Value(createdAt),
    );
  }

  factory LocalSource.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalSource(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      sourceType: serializer.fromJson<String>(json['sourceType']),
      rawText: serializer.fromJson<String?>(json['rawText']),
      sourceSummary: serializer.fromJson<String?>(json['sourceSummary']),
      saveRawText: serializer.fromJson<bool>(json['saveRawText']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'sourceType': serializer.toJson<String>(sourceType),
      'rawText': serializer.toJson<String?>(rawText),
      'sourceSummary': serializer.toJson<String?>(sourceSummary),
      'saveRawText': serializer.toJson<bool>(saveRawText),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  LocalSource copyWith(
          {String? id,
          String? userId,
          String? sourceType,
          Value<String?> rawText = const Value.absent(),
          Value<String?> sourceSummary = const Value.absent(),
          bool? saveRawText,
          DateTime? createdAt}) =>
      LocalSource(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        sourceType: sourceType ?? this.sourceType,
        rawText: rawText.present ? rawText.value : this.rawText,
        sourceSummary:
            sourceSummary.present ? sourceSummary.value : this.sourceSummary,
        saveRawText: saveRawText ?? this.saveRawText,
        createdAt: createdAt ?? this.createdAt,
      );
  LocalSource copyWithCompanion(LocalSourcesCompanion data) {
    return LocalSource(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      sourceType:
          data.sourceType.present ? data.sourceType.value : this.sourceType,
      rawText: data.rawText.present ? data.rawText.value : this.rawText,
      sourceSummary: data.sourceSummary.present
          ? data.sourceSummary.value
          : this.sourceSummary,
      saveRawText:
          data.saveRawText.present ? data.saveRawText.value : this.saveRawText,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalSource(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('sourceType: $sourceType, ')
          ..write('rawText: $rawText, ')
          ..write('sourceSummary: $sourceSummary, ')
          ..write('saveRawText: $saveRawText, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, userId, sourceType, rawText, sourceSummary, saveRawText, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalSource &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.sourceType == this.sourceType &&
          other.rawText == this.rawText &&
          other.sourceSummary == this.sourceSummary &&
          other.saveRawText == this.saveRawText &&
          other.createdAt == this.createdAt);
}

class LocalSourcesCompanion extends UpdateCompanion<LocalSource> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> sourceType;
  final Value<String?> rawText;
  final Value<String?> sourceSummary;
  final Value<bool> saveRawText;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const LocalSourcesCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.sourceType = const Value.absent(),
    this.rawText = const Value.absent(),
    this.sourceSummary = const Value.absent(),
    this.saveRawText = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalSourcesCompanion.insert({
    required String id,
    required String userId,
    required String sourceType,
    this.rawText = const Value.absent(),
    this.sourceSummary = const Value.absent(),
    this.saveRawText = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        userId = Value(userId),
        sourceType = Value(sourceType),
        createdAt = Value(createdAt);
  static Insertable<LocalSource> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? sourceType,
    Expression<String>? rawText,
    Expression<String>? sourceSummary,
    Expression<bool>? saveRawText,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (sourceType != null) 'source_type': sourceType,
      if (rawText != null) 'raw_text': rawText,
      if (sourceSummary != null) 'source_summary': sourceSummary,
      if (saveRawText != null) 'save_raw_text': saveRawText,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalSourcesCompanion copyWith(
      {Value<String>? id,
      Value<String>? userId,
      Value<String>? sourceType,
      Value<String?>? rawText,
      Value<String?>? sourceSummary,
      Value<bool>? saveRawText,
      Value<DateTime>? createdAt,
      Value<int>? rowid}) {
    return LocalSourcesCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      sourceType: sourceType ?? this.sourceType,
      rawText: rawText ?? this.rawText,
      sourceSummary: sourceSummary ?? this.sourceSummary,
      saveRawText: saveRawText ?? this.saveRawText,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (sourceType.present) {
      map['source_type'] = Variable<String>(sourceType.value);
    }
    if (rawText.present) {
      map['raw_text'] = Variable<String>(rawText.value);
    }
    if (sourceSummary.present) {
      map['source_summary'] = Variable<String>(sourceSummary.value);
    }
    if (saveRawText.present) {
      map['save_raw_text'] = Variable<bool>(saveRawText.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalSourcesCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('sourceType: $sourceType, ')
          ..write('rawText: $rawText, ')
          ..write('sourceSummary: $sourceSummary, ')
          ..write('saveRawText: $saveRawText, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalRemindersTable extends LocalReminders
    with TableInfo<$LocalRemindersTable, LocalReminder> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalRemindersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _taskIdMeta = const VerificationMeta('taskId');
  @override
  late final GeneratedColumn<String> taskId = GeneratedColumn<String>(
      'task_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _remindAtMeta =
      const VerificationMeta('remindAt');
  @override
  late final GeneratedColumn<DateTime> remindAt = GeneratedColumn<DateTime>(
      'remind_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _reminderTypeMeta =
      const VerificationMeta('reminderType');
  @override
  late final GeneratedColumn<String> reminderType = GeneratedColumn<String>(
      'reminder_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _notificationIdMeta =
      const VerificationMeta('notificationId');
  @override
  late final GeneratedColumn<int> notificationId = GeneratedColumn<int>(
      'notification_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _isScheduledMeta =
      const VerificationMeta('isScheduled');
  @override
  late final GeneratedColumn<bool> isScheduled = GeneratedColumn<bool>(
      'is_scheduled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_scheduled" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  List<GeneratedColumn> get $columns =>
      [id, taskId, userId, remindAt, reminderType, notificationId, isScheduled];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_reminders';
  @override
  VerificationContext validateIntegrity(Insertable<LocalReminder> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('task_id')) {
      context.handle(_taskIdMeta,
          taskId.isAcceptableOrUnknown(data['task_id']!, _taskIdMeta));
    } else if (isInserting) {
      context.missing(_taskIdMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('remind_at')) {
      context.handle(_remindAtMeta,
          remindAt.isAcceptableOrUnknown(data['remind_at']!, _remindAtMeta));
    } else if (isInserting) {
      context.missing(_remindAtMeta);
    }
    if (data.containsKey('reminder_type')) {
      context.handle(
          _reminderTypeMeta,
          reminderType.isAcceptableOrUnknown(
              data['reminder_type']!, _reminderTypeMeta));
    } else if (isInserting) {
      context.missing(_reminderTypeMeta);
    }
    if (data.containsKey('notification_id')) {
      context.handle(
          _notificationIdMeta,
          notificationId.isAcceptableOrUnknown(
              data['notification_id']!, _notificationIdMeta));
    } else if (isInserting) {
      context.missing(_notificationIdMeta);
    }
    if (data.containsKey('is_scheduled')) {
      context.handle(
          _isScheduledMeta,
          isScheduled.isAcceptableOrUnknown(
              data['is_scheduled']!, _isScheduledMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalReminder map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalReminder(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      taskId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}task_id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      remindAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}remind_at'])!,
      reminderType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}reminder_type'])!,
      notificationId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}notification_id'])!,
      isScheduled: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_scheduled'])!,
    );
  }

  @override
  $LocalRemindersTable createAlias(String alias) {
    return $LocalRemindersTable(attachedDatabase, alias);
  }
}

class LocalReminder extends DataClass implements Insertable<LocalReminder> {
  final String id;
  final String taskId;
  final String userId;
  final DateTime remindAt;
  final String reminderType;
  final int notificationId;
  final bool isScheduled;
  const LocalReminder(
      {required this.id,
      required this.taskId,
      required this.userId,
      required this.remindAt,
      required this.reminderType,
      required this.notificationId,
      required this.isScheduled});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['task_id'] = Variable<String>(taskId);
    map['user_id'] = Variable<String>(userId);
    map['remind_at'] = Variable<DateTime>(remindAt);
    map['reminder_type'] = Variable<String>(reminderType);
    map['notification_id'] = Variable<int>(notificationId);
    map['is_scheduled'] = Variable<bool>(isScheduled);
    return map;
  }

  LocalRemindersCompanion toCompanion(bool nullToAbsent) {
    return LocalRemindersCompanion(
      id: Value(id),
      taskId: Value(taskId),
      userId: Value(userId),
      remindAt: Value(remindAt),
      reminderType: Value(reminderType),
      notificationId: Value(notificationId),
      isScheduled: Value(isScheduled),
    );
  }

  factory LocalReminder.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalReminder(
      id: serializer.fromJson<String>(json['id']),
      taskId: serializer.fromJson<String>(json['taskId']),
      userId: serializer.fromJson<String>(json['userId']),
      remindAt: serializer.fromJson<DateTime>(json['remindAt']),
      reminderType: serializer.fromJson<String>(json['reminderType']),
      notificationId: serializer.fromJson<int>(json['notificationId']),
      isScheduled: serializer.fromJson<bool>(json['isScheduled']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'taskId': serializer.toJson<String>(taskId),
      'userId': serializer.toJson<String>(userId),
      'remindAt': serializer.toJson<DateTime>(remindAt),
      'reminderType': serializer.toJson<String>(reminderType),
      'notificationId': serializer.toJson<int>(notificationId),
      'isScheduled': serializer.toJson<bool>(isScheduled),
    };
  }

  LocalReminder copyWith(
          {String? id,
          String? taskId,
          String? userId,
          DateTime? remindAt,
          String? reminderType,
          int? notificationId,
          bool? isScheduled}) =>
      LocalReminder(
        id: id ?? this.id,
        taskId: taskId ?? this.taskId,
        userId: userId ?? this.userId,
        remindAt: remindAt ?? this.remindAt,
        reminderType: reminderType ?? this.reminderType,
        notificationId: notificationId ?? this.notificationId,
        isScheduled: isScheduled ?? this.isScheduled,
      );
  LocalReminder copyWithCompanion(LocalRemindersCompanion data) {
    return LocalReminder(
      id: data.id.present ? data.id.value : this.id,
      taskId: data.taskId.present ? data.taskId.value : this.taskId,
      userId: data.userId.present ? data.userId.value : this.userId,
      remindAt: data.remindAt.present ? data.remindAt.value : this.remindAt,
      reminderType: data.reminderType.present
          ? data.reminderType.value
          : this.reminderType,
      notificationId: data.notificationId.present
          ? data.notificationId.value
          : this.notificationId,
      isScheduled:
          data.isScheduled.present ? data.isScheduled.value : this.isScheduled,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalReminder(')
          ..write('id: $id, ')
          ..write('taskId: $taskId, ')
          ..write('userId: $userId, ')
          ..write('remindAt: $remindAt, ')
          ..write('reminderType: $reminderType, ')
          ..write('notificationId: $notificationId, ')
          ..write('isScheduled: $isScheduled')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, taskId, userId, remindAt, reminderType, notificationId, isScheduled);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalReminder &&
          other.id == this.id &&
          other.taskId == this.taskId &&
          other.userId == this.userId &&
          other.remindAt == this.remindAt &&
          other.reminderType == this.reminderType &&
          other.notificationId == this.notificationId &&
          other.isScheduled == this.isScheduled);
}

class LocalRemindersCompanion extends UpdateCompanion<LocalReminder> {
  final Value<String> id;
  final Value<String> taskId;
  final Value<String> userId;
  final Value<DateTime> remindAt;
  final Value<String> reminderType;
  final Value<int> notificationId;
  final Value<bool> isScheduled;
  final Value<int> rowid;
  const LocalRemindersCompanion({
    this.id = const Value.absent(),
    this.taskId = const Value.absent(),
    this.userId = const Value.absent(),
    this.remindAt = const Value.absent(),
    this.reminderType = const Value.absent(),
    this.notificationId = const Value.absent(),
    this.isScheduled = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalRemindersCompanion.insert({
    required String id,
    required String taskId,
    required String userId,
    required DateTime remindAt,
    required String reminderType,
    required int notificationId,
    this.isScheduled = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        taskId = Value(taskId),
        userId = Value(userId),
        remindAt = Value(remindAt),
        reminderType = Value(reminderType),
        notificationId = Value(notificationId);
  static Insertable<LocalReminder> custom({
    Expression<String>? id,
    Expression<String>? taskId,
    Expression<String>? userId,
    Expression<DateTime>? remindAt,
    Expression<String>? reminderType,
    Expression<int>? notificationId,
    Expression<bool>? isScheduled,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (taskId != null) 'task_id': taskId,
      if (userId != null) 'user_id': userId,
      if (remindAt != null) 'remind_at': remindAt,
      if (reminderType != null) 'reminder_type': reminderType,
      if (notificationId != null) 'notification_id': notificationId,
      if (isScheduled != null) 'is_scheduled': isScheduled,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalRemindersCompanion copyWith(
      {Value<String>? id,
      Value<String>? taskId,
      Value<String>? userId,
      Value<DateTime>? remindAt,
      Value<String>? reminderType,
      Value<int>? notificationId,
      Value<bool>? isScheduled,
      Value<int>? rowid}) {
    return LocalRemindersCompanion(
      id: id ?? this.id,
      taskId: taskId ?? this.taskId,
      userId: userId ?? this.userId,
      remindAt: remindAt ?? this.remindAt,
      reminderType: reminderType ?? this.reminderType,
      notificationId: notificationId ?? this.notificationId,
      isScheduled: isScheduled ?? this.isScheduled,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (taskId.present) {
      map['task_id'] = Variable<String>(taskId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (remindAt.present) {
      map['remind_at'] = Variable<DateTime>(remindAt.value);
    }
    if (reminderType.present) {
      map['reminder_type'] = Variable<String>(reminderType.value);
    }
    if (notificationId.present) {
      map['notification_id'] = Variable<int>(notificationId.value);
    }
    if (isScheduled.present) {
      map['is_scheduled'] = Variable<bool>(isScheduled.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalRemindersCompanion(')
          ..write('id: $id, ')
          ..write('taskId: $taskId, ')
          ..write('userId: $userId, ')
          ..write('remindAt: $remindAt, ')
          ..write('reminderType: $reminderType, ')
          ..write('notificationId: $notificationId, ')
          ..write('isScheduled: $isScheduled, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalSpacesTable extends LocalSpaces
    with TableInfo<$LocalSpacesTable, LocalSpace> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalSpacesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _ownerIdMeta =
      const VerificationMeta('ownerId');
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
      'owner_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _inviteCodeMeta =
      const VerificationMeta('inviteCode');
  @override
  late final GeneratedColumn<String> inviteCode = GeneratedColumn<String>(
      'invite_code', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _memberCountMeta =
      const VerificationMeta('memberCount');
  @override
  late final GeneratedColumn<int> memberCount = GeneratedColumn<int>(
      'member_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        name,
        type,
        ownerId,
        inviteCode,
        memberCount,
        deletedAt,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_spaces';
  @override
  VerificationContext validateIntegrity(Insertable<LocalSpace> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(_ownerIdMeta,
          ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta));
    }
    if (data.containsKey('invite_code')) {
      context.handle(
          _inviteCodeMeta,
          inviteCode.isAcceptableOrUnknown(
              data['invite_code']!, _inviteCodeMeta));
    }
    if (data.containsKey('member_count')) {
      context.handle(
          _memberCountMeta,
          memberCount.isAcceptableOrUnknown(
              data['member_count']!, _memberCountMeta));
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalSpace map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalSpace(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      ownerId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}owner_id']),
      inviteCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}invite_code']),
      memberCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}member_count'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $LocalSpacesTable createAlias(String alias) {
    return $LocalSpacesTable(attachedDatabase, alias);
  }
}

class LocalSpace extends DataClass implements Insertable<LocalSpace> {
  final String id;
  final String name;
  final String type;
  final String? ownerId;
  final String? inviteCode;
  final int memberCount;
  final DateTime? deletedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  const LocalSpace(
      {required this.id,
      required this.name,
      required this.type,
      this.ownerId,
      this.inviteCode,
      required this.memberCount,
      this.deletedAt,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || ownerId != null) {
      map['owner_id'] = Variable<String>(ownerId);
    }
    if (!nullToAbsent || inviteCode != null) {
      map['invite_code'] = Variable<String>(inviteCode);
    }
    map['member_count'] = Variable<int>(memberCount);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  LocalSpacesCompanion toCompanion(bool nullToAbsent) {
    return LocalSpacesCompanion(
      id: Value(id),
      name: Value(name),
      type: Value(type),
      ownerId: ownerId == null && nullToAbsent
          ? const Value.absent()
          : Value(ownerId),
      inviteCode: inviteCode == null && nullToAbsent
          ? const Value.absent()
          : Value(inviteCode),
      memberCount: Value(memberCount),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory LocalSpace.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalSpace(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      type: serializer.fromJson<String>(json['type']),
      ownerId: serializer.fromJson<String?>(json['ownerId']),
      inviteCode: serializer.fromJson<String?>(json['inviteCode']),
      memberCount: serializer.fromJson<int>(json['memberCount']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'type': serializer.toJson<String>(type),
      'ownerId': serializer.toJson<String?>(ownerId),
      'inviteCode': serializer.toJson<String?>(inviteCode),
      'memberCount': serializer.toJson<int>(memberCount),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  LocalSpace copyWith(
          {String? id,
          String? name,
          String? type,
          Value<String?> ownerId = const Value.absent(),
          Value<String?> inviteCode = const Value.absent(),
          int? memberCount,
          Value<DateTime?> deletedAt = const Value.absent(),
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      LocalSpace(
        id: id ?? this.id,
        name: name ?? this.name,
        type: type ?? this.type,
        ownerId: ownerId.present ? ownerId.value : this.ownerId,
        inviteCode: inviteCode.present ? inviteCode.value : this.inviteCode,
        memberCount: memberCount ?? this.memberCount,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  LocalSpace copyWithCompanion(LocalSpacesCompanion data) {
    return LocalSpace(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      type: data.type.present ? data.type.value : this.type,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      inviteCode:
          data.inviteCode.present ? data.inviteCode.value : this.inviteCode,
      memberCount:
          data.memberCount.present ? data.memberCount.value : this.memberCount,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalSpace(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('ownerId: $ownerId, ')
          ..write('inviteCode: $inviteCode, ')
          ..write('memberCount: $memberCount, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, type, ownerId, inviteCode,
      memberCount, deletedAt, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalSpace &&
          other.id == this.id &&
          other.name == this.name &&
          other.type == this.type &&
          other.ownerId == this.ownerId &&
          other.inviteCode == this.inviteCode &&
          other.memberCount == this.memberCount &&
          other.deletedAt == this.deletedAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class LocalSpacesCompanion extends UpdateCompanion<LocalSpace> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> type;
  final Value<String?> ownerId;
  final Value<String?> inviteCode;
  final Value<int> memberCount;
  final Value<DateTime?> deletedAt;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const LocalSpacesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.type = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.inviteCode = const Value.absent(),
    this.memberCount = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalSpacesCompanion.insert({
    required String id,
    required String name,
    required String type,
    this.ownerId = const Value.absent(),
    this.inviteCode = const Value.absent(),
    this.memberCount = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        name = Value(name),
        type = Value(type),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<LocalSpace> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? type,
    Expression<String>? ownerId,
    Expression<String>? inviteCode,
    Expression<int>? memberCount,
    Expression<DateTime>? deletedAt,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (type != null) 'type': type,
      if (ownerId != null) 'owner_id': ownerId,
      if (inviteCode != null) 'invite_code': inviteCode,
      if (memberCount != null) 'member_count': memberCount,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalSpacesCompanion copyWith(
      {Value<String>? id,
      Value<String>? name,
      Value<String>? type,
      Value<String?>? ownerId,
      Value<String?>? inviteCode,
      Value<int>? memberCount,
      Value<DateTime?>? deletedAt,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return LocalSpacesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      ownerId: ownerId ?? this.ownerId,
      inviteCode: inviteCode ?? this.inviteCode,
      memberCount: memberCount ?? this.memberCount,
      deletedAt: deletedAt ?? this.deletedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (inviteCode.present) {
      map['invite_code'] = Variable<String>(inviteCode.value);
    }
    if (memberCount.present) {
      map['member_count'] = Variable<int>(memberCount.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalSpacesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('ownerId: $ownerId, ')
          ..write('inviteCode: $inviteCode, ')
          ..write('memberCount: $memberCount, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalSpaceMembersTable extends LocalSpaceMembers
    with TableInfo<$LocalSpaceMembersTable, LocalSpaceMember> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalSpaceMembersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _spaceIdMeta =
      const VerificationMeta('spaceId');
  @override
  late final GeneratedColumn<String> spaceId = GeneratedColumn<String>(
      'space_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
      'role', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('active'));
  static const VerificationMeta _displayNameMeta =
      const VerificationMeta('displayName');
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
      'display_name', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _avatarUrlMeta =
      const VerificationMeta('avatarUrl');
  @override
  late final GeneratedColumn<String> avatarUrl = GeneratedColumn<String>(
      'avatar_url', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _joinedAtMeta =
      const VerificationMeta('joinedAt');
  @override
  late final GeneratedColumn<DateTime> joinedAt = GeneratedColumn<DateTime>(
      'joined_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _pinnedAtMeta =
      const VerificationMeta('pinnedAt');
  @override
  late final GeneratedColumn<DateTime> pinnedAt = GeneratedColumn<DateTime>(
      'pinned_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _approvedByMeta =
      const VerificationMeta('approvedBy');
  @override
  late final GeneratedColumn<String> approvedBy = GeneratedColumn<String>(
      'approved_by', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _approvedAtMeta =
      const VerificationMeta('approvedAt');
  @override
  late final GeneratedColumn<DateTime> approvedAt = GeneratedColumn<DateTime>(
      'approved_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _removedByMeta =
      const VerificationMeta('removedBy');
  @override
  late final GeneratedColumn<String> removedBy = GeneratedColumn<String>(
      'removed_by', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _removedAtMeta =
      const VerificationMeta('removedAt');
  @override
  late final GeneratedColumn<DateTime> removedAt = GeneratedColumn<DateTime>(
      'removed_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        spaceId,
        userId,
        role,
        status,
        displayName,
        avatarUrl,
        joinedAt,
        updatedAt,
        pinnedAt,
        approvedBy,
        approvedAt,
        removedBy,
        removedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_space_members';
  @override
  VerificationContext validateIntegrity(Insertable<LocalSpaceMember> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('space_id')) {
      context.handle(_spaceIdMeta,
          spaceId.isAcceptableOrUnknown(data['space_id']!, _spaceIdMeta));
    } else if (isInserting) {
      context.missing(_spaceIdMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
          _roleMeta, role.isAcceptableOrUnknown(data['role']!, _roleMeta));
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('display_name')) {
      context.handle(
          _displayNameMeta,
          displayName.isAcceptableOrUnknown(
              data['display_name']!, _displayNameMeta));
    }
    if (data.containsKey('avatar_url')) {
      context.handle(_avatarUrlMeta,
          avatarUrl.isAcceptableOrUnknown(data['avatar_url']!, _avatarUrlMeta));
    }
    if (data.containsKey('joined_at')) {
      context.handle(_joinedAtMeta,
          joinedAt.isAcceptableOrUnknown(data['joined_at']!, _joinedAtMeta));
    } else if (isInserting) {
      context.missing(_joinedAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    if (data.containsKey('pinned_at')) {
      context.handle(_pinnedAtMeta,
          pinnedAt.isAcceptableOrUnknown(data['pinned_at']!, _pinnedAtMeta));
    }
    if (data.containsKey('approved_by')) {
      context.handle(
          _approvedByMeta,
          approvedBy.isAcceptableOrUnknown(
              data['approved_by']!, _approvedByMeta));
    }
    if (data.containsKey('approved_at')) {
      context.handle(
          _approvedAtMeta,
          approvedAt.isAcceptableOrUnknown(
              data['approved_at']!, _approvedAtMeta));
    }
    if (data.containsKey('removed_by')) {
      context.handle(_removedByMeta,
          removedBy.isAcceptableOrUnknown(data['removed_by']!, _removedByMeta));
    }
    if (data.containsKey('removed_at')) {
      context.handle(_removedAtMeta,
          removedAt.isAcceptableOrUnknown(data['removed_at']!, _removedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
        {spaceId, userId},
      ];
  @override
  LocalSpaceMember map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalSpaceMember(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      spaceId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}space_id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      role: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}role'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      displayName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}display_name']),
      avatarUrl: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}avatar_url']),
      joinedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}joined_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      pinnedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}pinned_at']),
      approvedBy: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}approved_by']),
      approvedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}approved_at']),
      removedBy: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}removed_by']),
      removedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}removed_at']),
    );
  }

  @override
  $LocalSpaceMembersTable createAlias(String alias) {
    return $LocalSpaceMembersTable(attachedDatabase, alias);
  }
}

class LocalSpaceMember extends DataClass
    implements Insertable<LocalSpaceMember> {
  final String id;
  final String spaceId;
  final String userId;
  final String role;
  final String status;
  final String? displayName;
  final String? avatarUrl;
  final DateTime joinedAt;
  final DateTime updatedAt;
  final DateTime? pinnedAt;
  final String? approvedBy;
  final DateTime? approvedAt;
  final String? removedBy;
  final DateTime? removedAt;
  const LocalSpaceMember(
      {required this.id,
      required this.spaceId,
      required this.userId,
      required this.role,
      required this.status,
      this.displayName,
      this.avatarUrl,
      required this.joinedAt,
      required this.updatedAt,
      this.pinnedAt,
      this.approvedBy,
      this.approvedAt,
      this.removedBy,
      this.removedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['space_id'] = Variable<String>(spaceId);
    map['user_id'] = Variable<String>(userId);
    map['role'] = Variable<String>(role);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || displayName != null) {
      map['display_name'] = Variable<String>(displayName);
    }
    if (!nullToAbsent || avatarUrl != null) {
      map['avatar_url'] = Variable<String>(avatarUrl);
    }
    map['joined_at'] = Variable<DateTime>(joinedAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || pinnedAt != null) {
      map['pinned_at'] = Variable<DateTime>(pinnedAt);
    }
    if (!nullToAbsent || approvedBy != null) {
      map['approved_by'] = Variable<String>(approvedBy);
    }
    if (!nullToAbsent || approvedAt != null) {
      map['approved_at'] = Variable<DateTime>(approvedAt);
    }
    if (!nullToAbsent || removedBy != null) {
      map['removed_by'] = Variable<String>(removedBy);
    }
    if (!nullToAbsent || removedAt != null) {
      map['removed_at'] = Variable<DateTime>(removedAt);
    }
    return map;
  }

  LocalSpaceMembersCompanion toCompanion(bool nullToAbsent) {
    return LocalSpaceMembersCompanion(
      id: Value(id),
      spaceId: Value(spaceId),
      userId: Value(userId),
      role: Value(role),
      status: Value(status),
      displayName: displayName == null && nullToAbsent
          ? const Value.absent()
          : Value(displayName),
      avatarUrl: avatarUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(avatarUrl),
      joinedAt: Value(joinedAt),
      updatedAt: Value(updatedAt),
      pinnedAt: pinnedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(pinnedAt),
      approvedBy: approvedBy == null && nullToAbsent
          ? const Value.absent()
          : Value(approvedBy),
      approvedAt: approvedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(approvedAt),
      removedBy: removedBy == null && nullToAbsent
          ? const Value.absent()
          : Value(removedBy),
      removedAt: removedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(removedAt),
    );
  }

  factory LocalSpaceMember.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalSpaceMember(
      id: serializer.fromJson<String>(json['id']),
      spaceId: serializer.fromJson<String>(json['spaceId']),
      userId: serializer.fromJson<String>(json['userId']),
      role: serializer.fromJson<String>(json['role']),
      status: serializer.fromJson<String>(json['status']),
      displayName: serializer.fromJson<String?>(json['displayName']),
      avatarUrl: serializer.fromJson<String?>(json['avatarUrl']),
      joinedAt: serializer.fromJson<DateTime>(json['joinedAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      pinnedAt: serializer.fromJson<DateTime?>(json['pinnedAt']),
      approvedBy: serializer.fromJson<String?>(json['approvedBy']),
      approvedAt: serializer.fromJson<DateTime?>(json['approvedAt']),
      removedBy: serializer.fromJson<String?>(json['removedBy']),
      removedAt: serializer.fromJson<DateTime?>(json['removedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'spaceId': serializer.toJson<String>(spaceId),
      'userId': serializer.toJson<String>(userId),
      'role': serializer.toJson<String>(role),
      'status': serializer.toJson<String>(status),
      'displayName': serializer.toJson<String?>(displayName),
      'avatarUrl': serializer.toJson<String?>(avatarUrl),
      'joinedAt': serializer.toJson<DateTime>(joinedAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'pinnedAt': serializer.toJson<DateTime?>(pinnedAt),
      'approvedBy': serializer.toJson<String?>(approvedBy),
      'approvedAt': serializer.toJson<DateTime?>(approvedAt),
      'removedBy': serializer.toJson<String?>(removedBy),
      'removedAt': serializer.toJson<DateTime?>(removedAt),
    };
  }

  LocalSpaceMember copyWith(
          {String? id,
          String? spaceId,
          String? userId,
          String? role,
          String? status,
          Value<String?> displayName = const Value.absent(),
          Value<String?> avatarUrl = const Value.absent(),
          DateTime? joinedAt,
          DateTime? updatedAt,
          Value<DateTime?> pinnedAt = const Value.absent(),
          Value<String?> approvedBy = const Value.absent(),
          Value<DateTime?> approvedAt = const Value.absent(),
          Value<String?> removedBy = const Value.absent(),
          Value<DateTime?> removedAt = const Value.absent()}) =>
      LocalSpaceMember(
        id: id ?? this.id,
        spaceId: spaceId ?? this.spaceId,
        userId: userId ?? this.userId,
        role: role ?? this.role,
        status: status ?? this.status,
        displayName: displayName.present ? displayName.value : this.displayName,
        avatarUrl: avatarUrl.present ? avatarUrl.value : this.avatarUrl,
        joinedAt: joinedAt ?? this.joinedAt,
        updatedAt: updatedAt ?? this.updatedAt,
        pinnedAt: pinnedAt.present ? pinnedAt.value : this.pinnedAt,
        approvedBy: approvedBy.present ? approvedBy.value : this.approvedBy,
        approvedAt: approvedAt.present ? approvedAt.value : this.approvedAt,
        removedBy: removedBy.present ? removedBy.value : this.removedBy,
        removedAt: removedAt.present ? removedAt.value : this.removedAt,
      );
  LocalSpaceMember copyWithCompanion(LocalSpaceMembersCompanion data) {
    return LocalSpaceMember(
      id: data.id.present ? data.id.value : this.id,
      spaceId: data.spaceId.present ? data.spaceId.value : this.spaceId,
      userId: data.userId.present ? data.userId.value : this.userId,
      role: data.role.present ? data.role.value : this.role,
      status: data.status.present ? data.status.value : this.status,
      displayName:
          data.displayName.present ? data.displayName.value : this.displayName,
      avatarUrl: data.avatarUrl.present ? data.avatarUrl.value : this.avatarUrl,
      joinedAt: data.joinedAt.present ? data.joinedAt.value : this.joinedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      pinnedAt: data.pinnedAt.present ? data.pinnedAt.value : this.pinnedAt,
      approvedBy:
          data.approvedBy.present ? data.approvedBy.value : this.approvedBy,
      approvedAt:
          data.approvedAt.present ? data.approvedAt.value : this.approvedAt,
      removedBy: data.removedBy.present ? data.removedBy.value : this.removedBy,
      removedAt: data.removedAt.present ? data.removedAt.value : this.removedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalSpaceMember(')
          ..write('id: $id, ')
          ..write('spaceId: $spaceId, ')
          ..write('userId: $userId, ')
          ..write('role: $role, ')
          ..write('status: $status, ')
          ..write('displayName: $displayName, ')
          ..write('avatarUrl: $avatarUrl, ')
          ..write('joinedAt: $joinedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('pinnedAt: $pinnedAt, ')
          ..write('approvedBy: $approvedBy, ')
          ..write('approvedAt: $approvedAt, ')
          ..write('removedBy: $removedBy, ')
          ..write('removedAt: $removedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      spaceId,
      userId,
      role,
      status,
      displayName,
      avatarUrl,
      joinedAt,
      updatedAt,
      pinnedAt,
      approvedBy,
      approvedAt,
      removedBy,
      removedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalSpaceMember &&
          other.id == this.id &&
          other.spaceId == this.spaceId &&
          other.userId == this.userId &&
          other.role == this.role &&
          other.status == this.status &&
          other.displayName == this.displayName &&
          other.avatarUrl == this.avatarUrl &&
          other.joinedAt == this.joinedAt &&
          other.updatedAt == this.updatedAt &&
          other.pinnedAt == this.pinnedAt &&
          other.approvedBy == this.approvedBy &&
          other.approvedAt == this.approvedAt &&
          other.removedBy == this.removedBy &&
          other.removedAt == this.removedAt);
}

class LocalSpaceMembersCompanion extends UpdateCompanion<LocalSpaceMember> {
  final Value<String> id;
  final Value<String> spaceId;
  final Value<String> userId;
  final Value<String> role;
  final Value<String> status;
  final Value<String?> displayName;
  final Value<String?> avatarUrl;
  final Value<DateTime> joinedAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> pinnedAt;
  final Value<String?> approvedBy;
  final Value<DateTime?> approvedAt;
  final Value<String?> removedBy;
  final Value<DateTime?> removedAt;
  final Value<int> rowid;
  const LocalSpaceMembersCompanion({
    this.id = const Value.absent(),
    this.spaceId = const Value.absent(),
    this.userId = const Value.absent(),
    this.role = const Value.absent(),
    this.status = const Value.absent(),
    this.displayName = const Value.absent(),
    this.avatarUrl = const Value.absent(),
    this.joinedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.pinnedAt = const Value.absent(),
    this.approvedBy = const Value.absent(),
    this.approvedAt = const Value.absent(),
    this.removedBy = const Value.absent(),
    this.removedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalSpaceMembersCompanion.insert({
    required String id,
    required String spaceId,
    required String userId,
    required String role,
    this.status = const Value.absent(),
    this.displayName = const Value.absent(),
    this.avatarUrl = const Value.absent(),
    required DateTime joinedAt,
    this.updatedAt = const Value.absent(),
    this.pinnedAt = const Value.absent(),
    this.approvedBy = const Value.absent(),
    this.approvedAt = const Value.absent(),
    this.removedBy = const Value.absent(),
    this.removedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        spaceId = Value(spaceId),
        userId = Value(userId),
        role = Value(role),
        joinedAt = Value(joinedAt);
  static Insertable<LocalSpaceMember> custom({
    Expression<String>? id,
    Expression<String>? spaceId,
    Expression<String>? userId,
    Expression<String>? role,
    Expression<String>? status,
    Expression<String>? displayName,
    Expression<String>? avatarUrl,
    Expression<DateTime>? joinedAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? pinnedAt,
    Expression<String>? approvedBy,
    Expression<DateTime>? approvedAt,
    Expression<String>? removedBy,
    Expression<DateTime>? removedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (spaceId != null) 'space_id': spaceId,
      if (userId != null) 'user_id': userId,
      if (role != null) 'role': role,
      if (status != null) 'status': status,
      if (displayName != null) 'display_name': displayName,
      if (avatarUrl != null) 'avatar_url': avatarUrl,
      if (joinedAt != null) 'joined_at': joinedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (pinnedAt != null) 'pinned_at': pinnedAt,
      if (approvedBy != null) 'approved_by': approvedBy,
      if (approvedAt != null) 'approved_at': approvedAt,
      if (removedBy != null) 'removed_by': removedBy,
      if (removedAt != null) 'removed_at': removedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalSpaceMembersCompanion copyWith(
      {Value<String>? id,
      Value<String>? spaceId,
      Value<String>? userId,
      Value<String>? role,
      Value<String>? status,
      Value<String?>? displayName,
      Value<String?>? avatarUrl,
      Value<DateTime>? joinedAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? pinnedAt,
      Value<String?>? approvedBy,
      Value<DateTime?>? approvedAt,
      Value<String?>? removedBy,
      Value<DateTime?>? removedAt,
      Value<int>? rowid}) {
    return LocalSpaceMembersCompanion(
      id: id ?? this.id,
      spaceId: spaceId ?? this.spaceId,
      userId: userId ?? this.userId,
      role: role ?? this.role,
      status: status ?? this.status,
      displayName: displayName ?? this.displayName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      joinedAt: joinedAt ?? this.joinedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      pinnedAt: pinnedAt ?? this.pinnedAt,
      approvedBy: approvedBy ?? this.approvedBy,
      approvedAt: approvedAt ?? this.approvedAt,
      removedBy: removedBy ?? this.removedBy,
      removedAt: removedAt ?? this.removedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (spaceId.present) {
      map['space_id'] = Variable<String>(spaceId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (avatarUrl.present) {
      map['avatar_url'] = Variable<String>(avatarUrl.value);
    }
    if (joinedAt.present) {
      map['joined_at'] = Variable<DateTime>(joinedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (pinnedAt.present) {
      map['pinned_at'] = Variable<DateTime>(pinnedAt.value);
    }
    if (approvedBy.present) {
      map['approved_by'] = Variable<String>(approvedBy.value);
    }
    if (approvedAt.present) {
      map['approved_at'] = Variable<DateTime>(approvedAt.value);
    }
    if (removedBy.present) {
      map['removed_by'] = Variable<String>(removedBy.value);
    }
    if (removedAt.present) {
      map['removed_at'] = Variable<DateTime>(removedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalSpaceMembersCompanion(')
          ..write('id: $id, ')
          ..write('spaceId: $spaceId, ')
          ..write('userId: $userId, ')
          ..write('role: $role, ')
          ..write('status: $status, ')
          ..write('displayName: $displayName, ')
          ..write('avatarUrl: $avatarUrl, ')
          ..write('joinedAt: $joinedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('pinnedAt: $pinnedAt, ')
          ..write('approvedBy: $approvedBy, ')
          ..write('approvedAt: $approvedAt, ')
          ..write('removedBy: $removedBy, ')
          ..write('removedAt: $removedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalSharedTasksTable extends LocalSharedTasks
    with TableInfo<$LocalSharedTasksTable, LocalSharedTask> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalSharedTasksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _spaceIdMeta =
      const VerificationMeta('spaceId');
  @override
  late final GeneratedColumn<String> spaceId = GeneratedColumn<String>(
      'space_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dueAtMeta = const VerificationMeta('dueAt');
  @override
  late final GeneratedColumn<DateTime> dueAt = GeneratedColumn<DateTime>(
      'due_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _isImportantMeta =
      const VerificationMeta('isImportant');
  @override
  late final GeneratedColumn<bool> isImportant = GeneratedColumn<bool>(
      'is_important', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_important" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
      'note', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _sourceTextMeta =
      const VerificationMeta('sourceText');
  @override
  late final GeneratedColumn<String> sourceText = GeneratedColumn<String>(
      'source_text', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _sourceVisibleMeta =
      const VerificationMeta('sourceVisible');
  @override
  late final GeneratedColumn<bool> sourceVisible = GeneratedColumn<bool>(
      'source_visible', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("source_visible" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _createdByMeta =
      const VerificationMeta('createdBy');
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
      'created_by', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _assigneeIdMeta =
      const VerificationMeta('assigneeId');
  @override
  late final GeneratedColumn<String> assigneeId = GeneratedColumn<String>(
      'assignee_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('open'));
  static const VerificationMeta _postedByMeta =
      const VerificationMeta('postedBy');
  @override
  late final GeneratedColumn<String> postedBy = GeneratedColumn<String>(
      'posted_by', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _updatedByMeta =
      const VerificationMeta('updatedBy');
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>(
      'updated_by', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        title,
        spaceId,
        dueAt,
        isImportant,
        note,
        sourceText,
        sourceVisible,
        createdBy,
        assigneeId,
        status,
        postedBy,
        updatedBy,
        deletedAt,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_shared_tasks';
  @override
  VerificationContext validateIntegrity(Insertable<LocalSharedTask> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('space_id')) {
      context.handle(_spaceIdMeta,
          spaceId.isAcceptableOrUnknown(data['space_id']!, _spaceIdMeta));
    } else if (isInserting) {
      context.missing(_spaceIdMeta);
    }
    if (data.containsKey('due_at')) {
      context.handle(
          _dueAtMeta, dueAt.isAcceptableOrUnknown(data['due_at']!, _dueAtMeta));
    } else if (isInserting) {
      context.missing(_dueAtMeta);
    }
    if (data.containsKey('is_important')) {
      context.handle(
          _isImportantMeta,
          isImportant.isAcceptableOrUnknown(
              data['is_important']!, _isImportantMeta));
    }
    if (data.containsKey('note')) {
      context.handle(
          _noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    if (data.containsKey('source_text')) {
      context.handle(
          _sourceTextMeta,
          sourceText.isAcceptableOrUnknown(
              data['source_text']!, _sourceTextMeta));
    }
    if (data.containsKey('source_visible')) {
      context.handle(
          _sourceVisibleMeta,
          sourceVisible.isAcceptableOrUnknown(
              data['source_visible']!, _sourceVisibleMeta));
    }
    if (data.containsKey('created_by')) {
      context.handle(_createdByMeta,
          createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta));
    } else if (isInserting) {
      context.missing(_createdByMeta);
    }
    if (data.containsKey('assignee_id')) {
      context.handle(
          _assigneeIdMeta,
          assigneeId.isAcceptableOrUnknown(
              data['assignee_id']!, _assigneeIdMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('posted_by')) {
      context.handle(_postedByMeta,
          postedBy.isAcceptableOrUnknown(data['posted_by']!, _postedByMeta));
    }
    if (data.containsKey('updated_by')) {
      context.handle(_updatedByMeta,
          updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta));
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalSharedTask map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalSharedTask(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      spaceId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}space_id'])!,
      dueAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}due_at'])!,
      isImportant: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_important'])!,
      note: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}note']),
      sourceText: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}source_text']),
      sourceVisible: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}source_visible'])!,
      createdBy: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_by'])!,
      assigneeId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}assignee_id']),
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      postedBy: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}posted_by']),
      updatedBy: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}updated_by']),
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $LocalSharedTasksTable createAlias(String alias) {
    return $LocalSharedTasksTable(attachedDatabase, alias);
  }
}

class LocalSharedTask extends DataClass implements Insertable<LocalSharedTask> {
  final String id;
  final String title;
  final String spaceId;
  final DateTime dueAt;
  final bool isImportant;
  final String? note;
  final String? sourceText;
  final bool sourceVisible;
  final String createdBy;
  final String? assigneeId;
  final String status;
  final String? postedBy;
  final String? updatedBy;
  final DateTime? deletedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  const LocalSharedTask(
      {required this.id,
      required this.title,
      required this.spaceId,
      required this.dueAt,
      required this.isImportant,
      this.note,
      this.sourceText,
      required this.sourceVisible,
      required this.createdBy,
      this.assigneeId,
      required this.status,
      this.postedBy,
      this.updatedBy,
      this.deletedAt,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['space_id'] = Variable<String>(spaceId);
    map['due_at'] = Variable<DateTime>(dueAt);
    map['is_important'] = Variable<bool>(isImportant);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || sourceText != null) {
      map['source_text'] = Variable<String>(sourceText);
    }
    map['source_visible'] = Variable<bool>(sourceVisible);
    map['created_by'] = Variable<String>(createdBy);
    if (!nullToAbsent || assigneeId != null) {
      map['assignee_id'] = Variable<String>(assigneeId);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || postedBy != null) {
      map['posted_by'] = Variable<String>(postedBy);
    }
    if (!nullToAbsent || updatedBy != null) {
      map['updated_by'] = Variable<String>(updatedBy);
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  LocalSharedTasksCompanion toCompanion(bool nullToAbsent) {
    return LocalSharedTasksCompanion(
      id: Value(id),
      title: Value(title),
      spaceId: Value(spaceId),
      dueAt: Value(dueAt),
      isImportant: Value(isImportant),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      sourceText: sourceText == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceText),
      sourceVisible: Value(sourceVisible),
      createdBy: Value(createdBy),
      assigneeId: assigneeId == null && nullToAbsent
          ? const Value.absent()
          : Value(assigneeId),
      status: Value(status),
      postedBy: postedBy == null && nullToAbsent
          ? const Value.absent()
          : Value(postedBy),
      updatedBy: updatedBy == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedBy),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory LocalSharedTask.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalSharedTask(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      spaceId: serializer.fromJson<String>(json['spaceId']),
      dueAt: serializer.fromJson<DateTime>(json['dueAt']),
      isImportant: serializer.fromJson<bool>(json['isImportant']),
      note: serializer.fromJson<String?>(json['note']),
      sourceText: serializer.fromJson<String?>(json['sourceText']),
      sourceVisible: serializer.fromJson<bool>(json['sourceVisible']),
      createdBy: serializer.fromJson<String>(json['createdBy']),
      assigneeId: serializer.fromJson<String?>(json['assigneeId']),
      status: serializer.fromJson<String>(json['status']),
      postedBy: serializer.fromJson<String?>(json['postedBy']),
      updatedBy: serializer.fromJson<String?>(json['updatedBy']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'spaceId': serializer.toJson<String>(spaceId),
      'dueAt': serializer.toJson<DateTime>(dueAt),
      'isImportant': serializer.toJson<bool>(isImportant),
      'note': serializer.toJson<String?>(note),
      'sourceText': serializer.toJson<String?>(sourceText),
      'sourceVisible': serializer.toJson<bool>(sourceVisible),
      'createdBy': serializer.toJson<String>(createdBy),
      'assigneeId': serializer.toJson<String?>(assigneeId),
      'status': serializer.toJson<String>(status),
      'postedBy': serializer.toJson<String?>(postedBy),
      'updatedBy': serializer.toJson<String?>(updatedBy),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  LocalSharedTask copyWith(
          {String? id,
          String? title,
          String? spaceId,
          DateTime? dueAt,
          bool? isImportant,
          Value<String?> note = const Value.absent(),
          Value<String?> sourceText = const Value.absent(),
          bool? sourceVisible,
          String? createdBy,
          Value<String?> assigneeId = const Value.absent(),
          String? status,
          Value<String?> postedBy = const Value.absent(),
          Value<String?> updatedBy = const Value.absent(),
          Value<DateTime?> deletedAt = const Value.absent(),
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      LocalSharedTask(
        id: id ?? this.id,
        title: title ?? this.title,
        spaceId: spaceId ?? this.spaceId,
        dueAt: dueAt ?? this.dueAt,
        isImportant: isImportant ?? this.isImportant,
        note: note.present ? note.value : this.note,
        sourceText: sourceText.present ? sourceText.value : this.sourceText,
        sourceVisible: sourceVisible ?? this.sourceVisible,
        createdBy: createdBy ?? this.createdBy,
        assigneeId: assigneeId.present ? assigneeId.value : this.assigneeId,
        status: status ?? this.status,
        postedBy: postedBy.present ? postedBy.value : this.postedBy,
        updatedBy: updatedBy.present ? updatedBy.value : this.updatedBy,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  LocalSharedTask copyWithCompanion(LocalSharedTasksCompanion data) {
    return LocalSharedTask(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      spaceId: data.spaceId.present ? data.spaceId.value : this.spaceId,
      dueAt: data.dueAt.present ? data.dueAt.value : this.dueAt,
      isImportant:
          data.isImportant.present ? data.isImportant.value : this.isImportant,
      note: data.note.present ? data.note.value : this.note,
      sourceText:
          data.sourceText.present ? data.sourceText.value : this.sourceText,
      sourceVisible: data.sourceVisible.present
          ? data.sourceVisible.value
          : this.sourceVisible,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      assigneeId:
          data.assigneeId.present ? data.assigneeId.value : this.assigneeId,
      status: data.status.present ? data.status.value : this.status,
      postedBy: data.postedBy.present ? data.postedBy.value : this.postedBy,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalSharedTask(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('spaceId: $spaceId, ')
          ..write('dueAt: $dueAt, ')
          ..write('isImportant: $isImportant, ')
          ..write('note: $note, ')
          ..write('sourceText: $sourceText, ')
          ..write('sourceVisible: $sourceVisible, ')
          ..write('createdBy: $createdBy, ')
          ..write('assigneeId: $assigneeId, ')
          ..write('status: $status, ')
          ..write('postedBy: $postedBy, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      title,
      spaceId,
      dueAt,
      isImportant,
      note,
      sourceText,
      sourceVisible,
      createdBy,
      assigneeId,
      status,
      postedBy,
      updatedBy,
      deletedAt,
      createdAt,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalSharedTask &&
          other.id == this.id &&
          other.title == this.title &&
          other.spaceId == this.spaceId &&
          other.dueAt == this.dueAt &&
          other.isImportant == this.isImportant &&
          other.note == this.note &&
          other.sourceText == this.sourceText &&
          other.sourceVisible == this.sourceVisible &&
          other.createdBy == this.createdBy &&
          other.assigneeId == this.assigneeId &&
          other.status == this.status &&
          other.postedBy == this.postedBy &&
          other.updatedBy == this.updatedBy &&
          other.deletedAt == this.deletedAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class LocalSharedTasksCompanion extends UpdateCompanion<LocalSharedTask> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> spaceId;
  final Value<DateTime> dueAt;
  final Value<bool> isImportant;
  final Value<String?> note;
  final Value<String?> sourceText;
  final Value<bool> sourceVisible;
  final Value<String> createdBy;
  final Value<String?> assigneeId;
  final Value<String> status;
  final Value<String?> postedBy;
  final Value<String?> updatedBy;
  final Value<DateTime?> deletedAt;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const LocalSharedTasksCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.spaceId = const Value.absent(),
    this.dueAt = const Value.absent(),
    this.isImportant = const Value.absent(),
    this.note = const Value.absent(),
    this.sourceText = const Value.absent(),
    this.sourceVisible = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.assigneeId = const Value.absent(),
    this.status = const Value.absent(),
    this.postedBy = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalSharedTasksCompanion.insert({
    required String id,
    required String title,
    required String spaceId,
    required DateTime dueAt,
    this.isImportant = const Value.absent(),
    this.note = const Value.absent(),
    this.sourceText = const Value.absent(),
    this.sourceVisible = const Value.absent(),
    required String createdBy,
    this.assigneeId = const Value.absent(),
    this.status = const Value.absent(),
    this.postedBy = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        title = Value(title),
        spaceId = Value(spaceId),
        dueAt = Value(dueAt),
        createdBy = Value(createdBy),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<LocalSharedTask> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? spaceId,
    Expression<DateTime>? dueAt,
    Expression<bool>? isImportant,
    Expression<String>? note,
    Expression<String>? sourceText,
    Expression<bool>? sourceVisible,
    Expression<String>? createdBy,
    Expression<String>? assigneeId,
    Expression<String>? status,
    Expression<String>? postedBy,
    Expression<String>? updatedBy,
    Expression<DateTime>? deletedAt,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (spaceId != null) 'space_id': spaceId,
      if (dueAt != null) 'due_at': dueAt,
      if (isImportant != null) 'is_important': isImportant,
      if (note != null) 'note': note,
      if (sourceText != null) 'source_text': sourceText,
      if (sourceVisible != null) 'source_visible': sourceVisible,
      if (createdBy != null) 'created_by': createdBy,
      if (assigneeId != null) 'assignee_id': assigneeId,
      if (status != null) 'status': status,
      if (postedBy != null) 'posted_by': postedBy,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalSharedTasksCompanion copyWith(
      {Value<String>? id,
      Value<String>? title,
      Value<String>? spaceId,
      Value<DateTime>? dueAt,
      Value<bool>? isImportant,
      Value<String?>? note,
      Value<String?>? sourceText,
      Value<bool>? sourceVisible,
      Value<String>? createdBy,
      Value<String?>? assigneeId,
      Value<String>? status,
      Value<String?>? postedBy,
      Value<String?>? updatedBy,
      Value<DateTime?>? deletedAt,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return LocalSharedTasksCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      spaceId: spaceId ?? this.spaceId,
      dueAt: dueAt ?? this.dueAt,
      isImportant: isImportant ?? this.isImportant,
      note: note ?? this.note,
      sourceText: sourceText ?? this.sourceText,
      sourceVisible: sourceVisible ?? this.sourceVisible,
      createdBy: createdBy ?? this.createdBy,
      assigneeId: assigneeId ?? this.assigneeId,
      status: status ?? this.status,
      postedBy: postedBy ?? this.postedBy,
      updatedBy: updatedBy ?? this.updatedBy,
      deletedAt: deletedAt ?? this.deletedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (spaceId.present) {
      map['space_id'] = Variable<String>(spaceId.value);
    }
    if (dueAt.present) {
      map['due_at'] = Variable<DateTime>(dueAt.value);
    }
    if (isImportant.present) {
      map['is_important'] = Variable<bool>(isImportant.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (sourceText.present) {
      map['source_text'] = Variable<String>(sourceText.value);
    }
    if (sourceVisible.present) {
      map['source_visible'] = Variable<bool>(sourceVisible.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (assigneeId.present) {
      map['assignee_id'] = Variable<String>(assigneeId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (postedBy.present) {
      map['posted_by'] = Variable<String>(postedBy.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalSharedTasksCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('spaceId: $spaceId, ')
          ..write('dueAt: $dueAt, ')
          ..write('isImportant: $isImportant, ')
          ..write('note: $note, ')
          ..write('sourceText: $sourceText, ')
          ..write('sourceVisible: $sourceVisible, ')
          ..write('createdBy: $createdBy, ')
          ..write('assigneeId: $assigneeId, ')
          ..write('status: $status, ')
          ..write('postedBy: $postedBy, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalSharedTaskReceiptsTable extends LocalSharedTaskReceipts
    with TableInfo<$LocalSharedTaskReceiptsTable, LocalSharedTaskReceipt> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalSharedTaskReceiptsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _sharedTaskIdMeta =
      const VerificationMeta('sharedTaskId');
  @override
  late final GeneratedColumn<String> sharedTaskId = GeneratedColumn<String>(
      'shared_task_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  static const VerificationMeta _personalTaskIdMeta =
      const VerificationMeta('personalTaskId');
  @override
  late final GeneratedColumn<String> personalTaskId = GeneratedColumn<String>(
      'personal_task_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _pulledAtMeta =
      const VerificationMeta('pulledAt');
  @override
  late final GeneratedColumn<DateTime> pulledAt = GeneratedColumn<DateTime>(
      'pulled_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _ignoredAtMeta =
      const VerificationMeta('ignoredAt');
  @override
  late final GeneratedColumn<DateTime> ignoredAt = GeneratedColumn<DateTime>(
      'ignored_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [id, sharedTaskId, userId, status, personalTaskId, pulledAt, ignoredAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_shared_task_receipts';
  @override
  VerificationContext validateIntegrity(
      Insertable<LocalSharedTaskReceipt> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('shared_task_id')) {
      context.handle(
          _sharedTaskIdMeta,
          sharedTaskId.isAcceptableOrUnknown(
              data['shared_task_id']!, _sharedTaskIdMeta));
    } else if (isInserting) {
      context.missing(_sharedTaskIdMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('personal_task_id')) {
      context.handle(
          _personalTaskIdMeta,
          personalTaskId.isAcceptableOrUnknown(
              data['personal_task_id']!, _personalTaskIdMeta));
    }
    if (data.containsKey('pulled_at')) {
      context.handle(_pulledAtMeta,
          pulledAt.isAcceptableOrUnknown(data['pulled_at']!, _pulledAtMeta));
    }
    if (data.containsKey('ignored_at')) {
      context.handle(_ignoredAtMeta,
          ignoredAt.isAcceptableOrUnknown(data['ignored_at']!, _ignoredAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
        {sharedTaskId, userId},
      ];
  @override
  LocalSharedTaskReceipt map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalSharedTaskReceipt(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      sharedTaskId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}shared_task_id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      personalTaskId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}personal_task_id']),
      pulledAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}pulled_at']),
      ignoredAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}ignored_at']),
    );
  }

  @override
  $LocalSharedTaskReceiptsTable createAlias(String alias) {
    return $LocalSharedTaskReceiptsTable(attachedDatabase, alias);
  }
}

class LocalSharedTaskReceipt extends DataClass
    implements Insertable<LocalSharedTaskReceipt> {
  final String id;
  final String sharedTaskId;
  final String userId;
  final String status;
  final String? personalTaskId;
  final DateTime? pulledAt;
  final DateTime? ignoredAt;
  const LocalSharedTaskReceipt(
      {required this.id,
      required this.sharedTaskId,
      required this.userId,
      required this.status,
      this.personalTaskId,
      this.pulledAt,
      this.ignoredAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['shared_task_id'] = Variable<String>(sharedTaskId);
    map['user_id'] = Variable<String>(userId);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || personalTaskId != null) {
      map['personal_task_id'] = Variable<String>(personalTaskId);
    }
    if (!nullToAbsent || pulledAt != null) {
      map['pulled_at'] = Variable<DateTime>(pulledAt);
    }
    if (!nullToAbsent || ignoredAt != null) {
      map['ignored_at'] = Variable<DateTime>(ignoredAt);
    }
    return map;
  }

  LocalSharedTaskReceiptsCompanion toCompanion(bool nullToAbsent) {
    return LocalSharedTaskReceiptsCompanion(
      id: Value(id),
      sharedTaskId: Value(sharedTaskId),
      userId: Value(userId),
      status: Value(status),
      personalTaskId: personalTaskId == null && nullToAbsent
          ? const Value.absent()
          : Value(personalTaskId),
      pulledAt: pulledAt == null && nullToAbsent
          ? const Value.absent()
          : Value(pulledAt),
      ignoredAt: ignoredAt == null && nullToAbsent
          ? const Value.absent()
          : Value(ignoredAt),
    );
  }

  factory LocalSharedTaskReceipt.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalSharedTaskReceipt(
      id: serializer.fromJson<String>(json['id']),
      sharedTaskId: serializer.fromJson<String>(json['sharedTaskId']),
      userId: serializer.fromJson<String>(json['userId']),
      status: serializer.fromJson<String>(json['status']),
      personalTaskId: serializer.fromJson<String?>(json['personalTaskId']),
      pulledAt: serializer.fromJson<DateTime?>(json['pulledAt']),
      ignoredAt: serializer.fromJson<DateTime?>(json['ignoredAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sharedTaskId': serializer.toJson<String>(sharedTaskId),
      'userId': serializer.toJson<String>(userId),
      'status': serializer.toJson<String>(status),
      'personalTaskId': serializer.toJson<String?>(personalTaskId),
      'pulledAt': serializer.toJson<DateTime?>(pulledAt),
      'ignoredAt': serializer.toJson<DateTime?>(ignoredAt),
    };
  }

  LocalSharedTaskReceipt copyWith(
          {String? id,
          String? sharedTaskId,
          String? userId,
          String? status,
          Value<String?> personalTaskId = const Value.absent(),
          Value<DateTime?> pulledAt = const Value.absent(),
          Value<DateTime?> ignoredAt = const Value.absent()}) =>
      LocalSharedTaskReceipt(
        id: id ?? this.id,
        sharedTaskId: sharedTaskId ?? this.sharedTaskId,
        userId: userId ?? this.userId,
        status: status ?? this.status,
        personalTaskId:
            personalTaskId.present ? personalTaskId.value : this.personalTaskId,
        pulledAt: pulledAt.present ? pulledAt.value : this.pulledAt,
        ignoredAt: ignoredAt.present ? ignoredAt.value : this.ignoredAt,
      );
  LocalSharedTaskReceipt copyWithCompanion(
      LocalSharedTaskReceiptsCompanion data) {
    return LocalSharedTaskReceipt(
      id: data.id.present ? data.id.value : this.id,
      sharedTaskId: data.sharedTaskId.present
          ? data.sharedTaskId.value
          : this.sharedTaskId,
      userId: data.userId.present ? data.userId.value : this.userId,
      status: data.status.present ? data.status.value : this.status,
      personalTaskId: data.personalTaskId.present
          ? data.personalTaskId.value
          : this.personalTaskId,
      pulledAt: data.pulledAt.present ? data.pulledAt.value : this.pulledAt,
      ignoredAt: data.ignoredAt.present ? data.ignoredAt.value : this.ignoredAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalSharedTaskReceipt(')
          ..write('id: $id, ')
          ..write('sharedTaskId: $sharedTaskId, ')
          ..write('userId: $userId, ')
          ..write('status: $status, ')
          ..write('personalTaskId: $personalTaskId, ')
          ..write('pulledAt: $pulledAt, ')
          ..write('ignoredAt: $ignoredAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, sharedTaskId, userId, status, personalTaskId, pulledAt, ignoredAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalSharedTaskReceipt &&
          other.id == this.id &&
          other.sharedTaskId == this.sharedTaskId &&
          other.userId == this.userId &&
          other.status == this.status &&
          other.personalTaskId == this.personalTaskId &&
          other.pulledAt == this.pulledAt &&
          other.ignoredAt == this.ignoredAt);
}

class LocalSharedTaskReceiptsCompanion
    extends UpdateCompanion<LocalSharedTaskReceipt> {
  final Value<String> id;
  final Value<String> sharedTaskId;
  final Value<String> userId;
  final Value<String> status;
  final Value<String?> personalTaskId;
  final Value<DateTime?> pulledAt;
  final Value<DateTime?> ignoredAt;
  final Value<int> rowid;
  const LocalSharedTaskReceiptsCompanion({
    this.id = const Value.absent(),
    this.sharedTaskId = const Value.absent(),
    this.userId = const Value.absent(),
    this.status = const Value.absent(),
    this.personalTaskId = const Value.absent(),
    this.pulledAt = const Value.absent(),
    this.ignoredAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalSharedTaskReceiptsCompanion.insert({
    required String id,
    required String sharedTaskId,
    required String userId,
    this.status = const Value.absent(),
    this.personalTaskId = const Value.absent(),
    this.pulledAt = const Value.absent(),
    this.ignoredAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        sharedTaskId = Value(sharedTaskId),
        userId = Value(userId);
  static Insertable<LocalSharedTaskReceipt> custom({
    Expression<String>? id,
    Expression<String>? sharedTaskId,
    Expression<String>? userId,
    Expression<String>? status,
    Expression<String>? personalTaskId,
    Expression<DateTime>? pulledAt,
    Expression<DateTime>? ignoredAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sharedTaskId != null) 'shared_task_id': sharedTaskId,
      if (userId != null) 'user_id': userId,
      if (status != null) 'status': status,
      if (personalTaskId != null) 'personal_task_id': personalTaskId,
      if (pulledAt != null) 'pulled_at': pulledAt,
      if (ignoredAt != null) 'ignored_at': ignoredAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalSharedTaskReceiptsCompanion copyWith(
      {Value<String>? id,
      Value<String>? sharedTaskId,
      Value<String>? userId,
      Value<String>? status,
      Value<String?>? personalTaskId,
      Value<DateTime?>? pulledAt,
      Value<DateTime?>? ignoredAt,
      Value<int>? rowid}) {
    return LocalSharedTaskReceiptsCompanion(
      id: id ?? this.id,
      sharedTaskId: sharedTaskId ?? this.sharedTaskId,
      userId: userId ?? this.userId,
      status: status ?? this.status,
      personalTaskId: personalTaskId ?? this.personalTaskId,
      pulledAt: pulledAt ?? this.pulledAt,
      ignoredAt: ignoredAt ?? this.ignoredAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sharedTaskId.present) {
      map['shared_task_id'] = Variable<String>(sharedTaskId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (personalTaskId.present) {
      map['personal_task_id'] = Variable<String>(personalTaskId.value);
    }
    if (pulledAt.present) {
      map['pulled_at'] = Variable<DateTime>(pulledAt.value);
    }
    if (ignoredAt.present) {
      map['ignored_at'] = Variable<DateTime>(ignoredAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalSharedTaskReceiptsCompanion(')
          ..write('id: $id, ')
          ..write('sharedTaskId: $sharedTaskId, ')
          ..write('userId: $userId, ')
          ..write('status: $status, ')
          ..write('personalTaskId: $personalTaskId, ')
          ..write('pulledAt: $pulledAt, ')
          ..write('ignoredAt: $ignoredAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalSharedTaskUpdateEventsTable extends LocalSharedTaskUpdateEvents
    with
        TableInfo<$LocalSharedTaskUpdateEventsTable,
            LocalSharedTaskUpdateEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalSharedTaskUpdateEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _sharedTaskIdMeta =
      const VerificationMeta('sharedTaskId');
  @override
  late final GeneratedColumn<String> sharedTaskId = GeneratedColumn<String>(
      'shared_task_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _updatedByMeta =
      const VerificationMeta('updatedBy');
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>(
      'updated_by', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _changedFieldsJsonMeta =
      const VerificationMeta('changedFieldsJson');
  @override
  late final GeneratedColumn<String> changedFieldsJson =
      GeneratedColumn<String>('changed_fields_json', aliasedName, false,
          type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _oldSnapshotJsonMeta =
      const VerificationMeta('oldSnapshotJson');
  @override
  late final GeneratedColumn<String> oldSnapshotJson = GeneratedColumn<String>(
      'old_snapshot_json', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _newSnapshotJsonMeta =
      const VerificationMeta('newSnapshotJson');
  @override
  late final GeneratedColumn<String> newSnapshotJson = GeneratedColumn<String>(
      'new_snapshot_json', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        sharedTaskId,
        updatedBy,
        changedFieldsJson,
        oldSnapshotJson,
        newSnapshotJson,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_shared_task_update_events';
  @override
  VerificationContext validateIntegrity(
      Insertable<LocalSharedTaskUpdateEvent> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('shared_task_id')) {
      context.handle(
          _sharedTaskIdMeta,
          sharedTaskId.isAcceptableOrUnknown(
              data['shared_task_id']!, _sharedTaskIdMeta));
    } else if (isInserting) {
      context.missing(_sharedTaskIdMeta);
    }
    if (data.containsKey('updated_by')) {
      context.handle(_updatedByMeta,
          updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta));
    } else if (isInserting) {
      context.missing(_updatedByMeta);
    }
    if (data.containsKey('changed_fields_json')) {
      context.handle(
          _changedFieldsJsonMeta,
          changedFieldsJson.isAcceptableOrUnknown(
              data['changed_fields_json']!, _changedFieldsJsonMeta));
    } else if (isInserting) {
      context.missing(_changedFieldsJsonMeta);
    }
    if (data.containsKey('old_snapshot_json')) {
      context.handle(
          _oldSnapshotJsonMeta,
          oldSnapshotJson.isAcceptableOrUnknown(
              data['old_snapshot_json']!, _oldSnapshotJsonMeta));
    }
    if (data.containsKey('new_snapshot_json')) {
      context.handle(
          _newSnapshotJsonMeta,
          newSnapshotJson.isAcceptableOrUnknown(
              data['new_snapshot_json']!, _newSnapshotJsonMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalSharedTaskUpdateEvent map(Map<String, dynamic> data,
      {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalSharedTaskUpdateEvent(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      sharedTaskId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}shared_task_id'])!,
      updatedBy: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}updated_by'])!,
      changedFieldsJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}changed_fields_json'])!,
      oldSnapshotJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}old_snapshot_json']),
      newSnapshotJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}new_snapshot_json']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $LocalSharedTaskUpdateEventsTable createAlias(String alias) {
    return $LocalSharedTaskUpdateEventsTable(attachedDatabase, alias);
  }
}

class LocalSharedTaskUpdateEvent extends DataClass
    implements Insertable<LocalSharedTaskUpdateEvent> {
  final String id;
  final String sharedTaskId;
  final String updatedBy;
  final String changedFieldsJson;
  final String? oldSnapshotJson;
  final String? newSnapshotJson;
  final DateTime createdAt;
  const LocalSharedTaskUpdateEvent(
      {required this.id,
      required this.sharedTaskId,
      required this.updatedBy,
      required this.changedFieldsJson,
      this.oldSnapshotJson,
      this.newSnapshotJson,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['shared_task_id'] = Variable<String>(sharedTaskId);
    map['updated_by'] = Variable<String>(updatedBy);
    map['changed_fields_json'] = Variable<String>(changedFieldsJson);
    if (!nullToAbsent || oldSnapshotJson != null) {
      map['old_snapshot_json'] = Variable<String>(oldSnapshotJson);
    }
    if (!nullToAbsent || newSnapshotJson != null) {
      map['new_snapshot_json'] = Variable<String>(newSnapshotJson);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  LocalSharedTaskUpdateEventsCompanion toCompanion(bool nullToAbsent) {
    return LocalSharedTaskUpdateEventsCompanion(
      id: Value(id),
      sharedTaskId: Value(sharedTaskId),
      updatedBy: Value(updatedBy),
      changedFieldsJson: Value(changedFieldsJson),
      oldSnapshotJson: oldSnapshotJson == null && nullToAbsent
          ? const Value.absent()
          : Value(oldSnapshotJson),
      newSnapshotJson: newSnapshotJson == null && nullToAbsent
          ? const Value.absent()
          : Value(newSnapshotJson),
      createdAt: Value(createdAt),
    );
  }

  factory LocalSharedTaskUpdateEvent.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalSharedTaskUpdateEvent(
      id: serializer.fromJson<String>(json['id']),
      sharedTaskId: serializer.fromJson<String>(json['sharedTaskId']),
      updatedBy: serializer.fromJson<String>(json['updatedBy']),
      changedFieldsJson: serializer.fromJson<String>(json['changedFieldsJson']),
      oldSnapshotJson: serializer.fromJson<String?>(json['oldSnapshotJson']),
      newSnapshotJson: serializer.fromJson<String?>(json['newSnapshotJson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sharedTaskId': serializer.toJson<String>(sharedTaskId),
      'updatedBy': serializer.toJson<String>(updatedBy),
      'changedFieldsJson': serializer.toJson<String>(changedFieldsJson),
      'oldSnapshotJson': serializer.toJson<String?>(oldSnapshotJson),
      'newSnapshotJson': serializer.toJson<String?>(newSnapshotJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  LocalSharedTaskUpdateEvent copyWith(
          {String? id,
          String? sharedTaskId,
          String? updatedBy,
          String? changedFieldsJson,
          Value<String?> oldSnapshotJson = const Value.absent(),
          Value<String?> newSnapshotJson = const Value.absent(),
          DateTime? createdAt}) =>
      LocalSharedTaskUpdateEvent(
        id: id ?? this.id,
        sharedTaskId: sharedTaskId ?? this.sharedTaskId,
        updatedBy: updatedBy ?? this.updatedBy,
        changedFieldsJson: changedFieldsJson ?? this.changedFieldsJson,
        oldSnapshotJson: oldSnapshotJson.present
            ? oldSnapshotJson.value
            : this.oldSnapshotJson,
        newSnapshotJson: newSnapshotJson.present
            ? newSnapshotJson.value
            : this.newSnapshotJson,
        createdAt: createdAt ?? this.createdAt,
      );
  LocalSharedTaskUpdateEvent copyWithCompanion(
      LocalSharedTaskUpdateEventsCompanion data) {
    return LocalSharedTaskUpdateEvent(
      id: data.id.present ? data.id.value : this.id,
      sharedTaskId: data.sharedTaskId.present
          ? data.sharedTaskId.value
          : this.sharedTaskId,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      changedFieldsJson: data.changedFieldsJson.present
          ? data.changedFieldsJson.value
          : this.changedFieldsJson,
      oldSnapshotJson: data.oldSnapshotJson.present
          ? data.oldSnapshotJson.value
          : this.oldSnapshotJson,
      newSnapshotJson: data.newSnapshotJson.present
          ? data.newSnapshotJson.value
          : this.newSnapshotJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalSharedTaskUpdateEvent(')
          ..write('id: $id, ')
          ..write('sharedTaskId: $sharedTaskId, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('changedFieldsJson: $changedFieldsJson, ')
          ..write('oldSnapshotJson: $oldSnapshotJson, ')
          ..write('newSnapshotJson: $newSnapshotJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, sharedTaskId, updatedBy,
      changedFieldsJson, oldSnapshotJson, newSnapshotJson, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalSharedTaskUpdateEvent &&
          other.id == this.id &&
          other.sharedTaskId == this.sharedTaskId &&
          other.updatedBy == this.updatedBy &&
          other.changedFieldsJson == this.changedFieldsJson &&
          other.oldSnapshotJson == this.oldSnapshotJson &&
          other.newSnapshotJson == this.newSnapshotJson &&
          other.createdAt == this.createdAt);
}

class LocalSharedTaskUpdateEventsCompanion
    extends UpdateCompanion<LocalSharedTaskUpdateEvent> {
  final Value<String> id;
  final Value<String> sharedTaskId;
  final Value<String> updatedBy;
  final Value<String> changedFieldsJson;
  final Value<String?> oldSnapshotJson;
  final Value<String?> newSnapshotJson;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const LocalSharedTaskUpdateEventsCompanion({
    this.id = const Value.absent(),
    this.sharedTaskId = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.changedFieldsJson = const Value.absent(),
    this.oldSnapshotJson = const Value.absent(),
    this.newSnapshotJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalSharedTaskUpdateEventsCompanion.insert({
    required String id,
    required String sharedTaskId,
    required String updatedBy,
    required String changedFieldsJson,
    this.oldSnapshotJson = const Value.absent(),
    this.newSnapshotJson = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        sharedTaskId = Value(sharedTaskId),
        updatedBy = Value(updatedBy),
        changedFieldsJson = Value(changedFieldsJson),
        createdAt = Value(createdAt);
  static Insertable<LocalSharedTaskUpdateEvent> custom({
    Expression<String>? id,
    Expression<String>? sharedTaskId,
    Expression<String>? updatedBy,
    Expression<String>? changedFieldsJson,
    Expression<String>? oldSnapshotJson,
    Expression<String>? newSnapshotJson,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sharedTaskId != null) 'shared_task_id': sharedTaskId,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (changedFieldsJson != null) 'changed_fields_json': changedFieldsJson,
      if (oldSnapshotJson != null) 'old_snapshot_json': oldSnapshotJson,
      if (newSnapshotJson != null) 'new_snapshot_json': newSnapshotJson,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalSharedTaskUpdateEventsCompanion copyWith(
      {Value<String>? id,
      Value<String>? sharedTaskId,
      Value<String>? updatedBy,
      Value<String>? changedFieldsJson,
      Value<String?>? oldSnapshotJson,
      Value<String?>? newSnapshotJson,
      Value<DateTime>? createdAt,
      Value<int>? rowid}) {
    return LocalSharedTaskUpdateEventsCompanion(
      id: id ?? this.id,
      sharedTaskId: sharedTaskId ?? this.sharedTaskId,
      updatedBy: updatedBy ?? this.updatedBy,
      changedFieldsJson: changedFieldsJson ?? this.changedFieldsJson,
      oldSnapshotJson: oldSnapshotJson ?? this.oldSnapshotJson,
      newSnapshotJson: newSnapshotJson ?? this.newSnapshotJson,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sharedTaskId.present) {
      map['shared_task_id'] = Variable<String>(sharedTaskId.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (changedFieldsJson.present) {
      map['changed_fields_json'] = Variable<String>(changedFieldsJson.value);
    }
    if (oldSnapshotJson.present) {
      map['old_snapshot_json'] = Variable<String>(oldSnapshotJson.value);
    }
    if (newSnapshotJson.present) {
      map['new_snapshot_json'] = Variable<String>(newSnapshotJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalSharedTaskUpdateEventsCompanion(')
          ..write('id: $id, ')
          ..write('sharedTaskId: $sharedTaskId, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('changedFieldsJson: $changedFieldsJson, ')
          ..write('oldSnapshotJson: $oldSnapshotJson, ')
          ..write('newSnapshotJson: $newSnapshotJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalSpaceTaskTemplatesTable extends LocalSpaceTaskTemplates
    with TableInfo<$LocalSpaceTaskTemplatesTable, LocalSpaceTaskTemplate> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalSpaceTaskTemplatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _spaceIdMeta =
      const VerificationMeta('spaceId');
  @override
  late final GeneratedColumn<String> spaceId = GeneratedColumn<String>(
      'space_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _createdByMeta =
      const VerificationMeta('createdBy');
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
      'created_by', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
      'note', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _isImportantMeta =
      const VerificationMeta('isImportant');
  @override
  late final GeneratedColumn<bool> isImportant = GeneratedColumn<bool>(
      'is_important', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_important" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _daysFromNowMeta =
      const VerificationMeta('daysFromNow');
  @override
  late final GeneratedColumn<int> daysFromNow = GeneratedColumn<int>(
      'days_from_now', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _hourMeta = const VerificationMeta('hour');
  @override
  late final GeneratedColumn<int> hour = GeneratedColumn<int>(
      'hour', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _minuteMeta = const VerificationMeta('minute');
  @override
  late final GeneratedColumn<int> minute = GeneratedColumn<int>(
      'minute', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        spaceId,
        createdBy,
        name,
        title,
        note,
        isImportant,
        daysFromNow,
        hour,
        minute,
        createdAt,
        updatedAt,
        deletedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_space_task_templates';
  @override
  VerificationContext validateIntegrity(
      Insertable<LocalSpaceTaskTemplate> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('space_id')) {
      context.handle(_spaceIdMeta,
          spaceId.isAcceptableOrUnknown(data['space_id']!, _spaceIdMeta));
    } else if (isInserting) {
      context.missing(_spaceIdMeta);
    }
    if (data.containsKey('created_by')) {
      context.handle(_createdByMeta,
          createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta));
    } else if (isInserting) {
      context.missing(_createdByMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
          _noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    if (data.containsKey('is_important')) {
      context.handle(
          _isImportantMeta,
          isImportant.isAcceptableOrUnknown(
              data['is_important']!, _isImportantMeta));
    }
    if (data.containsKey('days_from_now')) {
      context.handle(
          _daysFromNowMeta,
          daysFromNow.isAcceptableOrUnknown(
              data['days_from_now']!, _daysFromNowMeta));
    }
    if (data.containsKey('hour')) {
      context.handle(
          _hourMeta, hour.isAcceptableOrUnknown(data['hour']!, _hourMeta));
    } else if (isInserting) {
      context.missing(_hourMeta);
    }
    if (data.containsKey('minute')) {
      context.handle(_minuteMeta,
          minute.isAcceptableOrUnknown(data['minute']!, _minuteMeta));
    } else if (isInserting) {
      context.missing(_minuteMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalSpaceTaskTemplate map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalSpaceTaskTemplate(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      spaceId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}space_id'])!,
      createdBy: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_by'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      note: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}note'])!,
      isImportant: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_important'])!,
      daysFromNow: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}days_from_now'])!,
      hour: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}hour'])!,
      minute: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}minute'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $LocalSpaceTaskTemplatesTable createAlias(String alias) {
    return $LocalSpaceTaskTemplatesTable(attachedDatabase, alias);
  }
}

class LocalSpaceTaskTemplate extends DataClass
    implements Insertable<LocalSpaceTaskTemplate> {
  final String id;
  final String spaceId;
  final String createdBy;
  final String name;
  final String title;
  final String note;
  final bool isImportant;
  final int daysFromNow;
  final int hour;
  final int minute;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const LocalSpaceTaskTemplate(
      {required this.id,
      required this.spaceId,
      required this.createdBy,
      required this.name,
      required this.title,
      required this.note,
      required this.isImportant,
      required this.daysFromNow,
      required this.hour,
      required this.minute,
      required this.createdAt,
      required this.updatedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['space_id'] = Variable<String>(spaceId);
    map['created_by'] = Variable<String>(createdBy);
    map['name'] = Variable<String>(name);
    map['title'] = Variable<String>(title);
    map['note'] = Variable<String>(note);
    map['is_important'] = Variable<bool>(isImportant);
    map['days_from_now'] = Variable<int>(daysFromNow);
    map['hour'] = Variable<int>(hour);
    map['minute'] = Variable<int>(minute);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  LocalSpaceTaskTemplatesCompanion toCompanion(bool nullToAbsent) {
    return LocalSpaceTaskTemplatesCompanion(
      id: Value(id),
      spaceId: Value(spaceId),
      createdBy: Value(createdBy),
      name: Value(name),
      title: Value(title),
      note: Value(note),
      isImportant: Value(isImportant),
      daysFromNow: Value(daysFromNow),
      hour: Value(hour),
      minute: Value(minute),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory LocalSpaceTaskTemplate.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalSpaceTaskTemplate(
      id: serializer.fromJson<String>(json['id']),
      spaceId: serializer.fromJson<String>(json['spaceId']),
      createdBy: serializer.fromJson<String>(json['createdBy']),
      name: serializer.fromJson<String>(json['name']),
      title: serializer.fromJson<String>(json['title']),
      note: serializer.fromJson<String>(json['note']),
      isImportant: serializer.fromJson<bool>(json['isImportant']),
      daysFromNow: serializer.fromJson<int>(json['daysFromNow']),
      hour: serializer.fromJson<int>(json['hour']),
      minute: serializer.fromJson<int>(json['minute']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'spaceId': serializer.toJson<String>(spaceId),
      'createdBy': serializer.toJson<String>(createdBy),
      'name': serializer.toJson<String>(name),
      'title': serializer.toJson<String>(title),
      'note': serializer.toJson<String>(note),
      'isImportant': serializer.toJson<bool>(isImportant),
      'daysFromNow': serializer.toJson<int>(daysFromNow),
      'hour': serializer.toJson<int>(hour),
      'minute': serializer.toJson<int>(minute),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  LocalSpaceTaskTemplate copyWith(
          {String? id,
          String? spaceId,
          String? createdBy,
          String? name,
          String? title,
          String? note,
          bool? isImportant,
          int? daysFromNow,
          int? hour,
          int? minute,
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<DateTime?> deletedAt = const Value.absent()}) =>
      LocalSpaceTaskTemplate(
        id: id ?? this.id,
        spaceId: spaceId ?? this.spaceId,
        createdBy: createdBy ?? this.createdBy,
        name: name ?? this.name,
        title: title ?? this.title,
        note: note ?? this.note,
        isImportant: isImportant ?? this.isImportant,
        daysFromNow: daysFromNow ?? this.daysFromNow,
        hour: hour ?? this.hour,
        minute: minute ?? this.minute,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  LocalSpaceTaskTemplate copyWithCompanion(
      LocalSpaceTaskTemplatesCompanion data) {
    return LocalSpaceTaskTemplate(
      id: data.id.present ? data.id.value : this.id,
      spaceId: data.spaceId.present ? data.spaceId.value : this.spaceId,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      name: data.name.present ? data.name.value : this.name,
      title: data.title.present ? data.title.value : this.title,
      note: data.note.present ? data.note.value : this.note,
      isImportant:
          data.isImportant.present ? data.isImportant.value : this.isImportant,
      daysFromNow:
          data.daysFromNow.present ? data.daysFromNow.value : this.daysFromNow,
      hour: data.hour.present ? data.hour.value : this.hour,
      minute: data.minute.present ? data.minute.value : this.minute,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalSpaceTaskTemplate(')
          ..write('id: $id, ')
          ..write('spaceId: $spaceId, ')
          ..write('createdBy: $createdBy, ')
          ..write('name: $name, ')
          ..write('title: $title, ')
          ..write('note: $note, ')
          ..write('isImportant: $isImportant, ')
          ..write('daysFromNow: $daysFromNow, ')
          ..write('hour: $hour, ')
          ..write('minute: $minute, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, spaceId, createdBy, name, title, note,
      isImportant, daysFromNow, hour, minute, createdAt, updatedAt, deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalSpaceTaskTemplate &&
          other.id == this.id &&
          other.spaceId == this.spaceId &&
          other.createdBy == this.createdBy &&
          other.name == this.name &&
          other.title == this.title &&
          other.note == this.note &&
          other.isImportant == this.isImportant &&
          other.daysFromNow == this.daysFromNow &&
          other.hour == this.hour &&
          other.minute == this.minute &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class LocalSpaceTaskTemplatesCompanion
    extends UpdateCompanion<LocalSpaceTaskTemplate> {
  final Value<String> id;
  final Value<String> spaceId;
  final Value<String> createdBy;
  final Value<String> name;
  final Value<String> title;
  final Value<String> note;
  final Value<bool> isImportant;
  final Value<int> daysFromNow;
  final Value<int> hour;
  final Value<int> minute;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const LocalSpaceTaskTemplatesCompanion({
    this.id = const Value.absent(),
    this.spaceId = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.name = const Value.absent(),
    this.title = const Value.absent(),
    this.note = const Value.absent(),
    this.isImportant = const Value.absent(),
    this.daysFromNow = const Value.absent(),
    this.hour = const Value.absent(),
    this.minute = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalSpaceTaskTemplatesCompanion.insert({
    required String id,
    required String spaceId,
    required String createdBy,
    required String name,
    required String title,
    this.note = const Value.absent(),
    this.isImportant = const Value.absent(),
    this.daysFromNow = const Value.absent(),
    required int hour,
    required int minute,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        spaceId = Value(spaceId),
        createdBy = Value(createdBy),
        name = Value(name),
        title = Value(title),
        hour = Value(hour),
        minute = Value(minute),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<LocalSpaceTaskTemplate> custom({
    Expression<String>? id,
    Expression<String>? spaceId,
    Expression<String>? createdBy,
    Expression<String>? name,
    Expression<String>? title,
    Expression<String>? note,
    Expression<bool>? isImportant,
    Expression<int>? daysFromNow,
    Expression<int>? hour,
    Expression<int>? minute,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (spaceId != null) 'space_id': spaceId,
      if (createdBy != null) 'created_by': createdBy,
      if (name != null) 'name': name,
      if (title != null) 'title': title,
      if (note != null) 'note': note,
      if (isImportant != null) 'is_important': isImportant,
      if (daysFromNow != null) 'days_from_now': daysFromNow,
      if (hour != null) 'hour': hour,
      if (minute != null) 'minute': minute,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalSpaceTaskTemplatesCompanion copyWith(
      {Value<String>? id,
      Value<String>? spaceId,
      Value<String>? createdBy,
      Value<String>? name,
      Value<String>? title,
      Value<String>? note,
      Value<bool>? isImportant,
      Value<int>? daysFromNow,
      Value<int>? hour,
      Value<int>? minute,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? deletedAt,
      Value<int>? rowid}) {
    return LocalSpaceTaskTemplatesCompanion(
      id: id ?? this.id,
      spaceId: spaceId ?? this.spaceId,
      createdBy: createdBy ?? this.createdBy,
      name: name ?? this.name,
      title: title ?? this.title,
      note: note ?? this.note,
      isImportant: isImportant ?? this.isImportant,
      daysFromNow: daysFromNow ?? this.daysFromNow,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (spaceId.present) {
      map['space_id'] = Variable<String>(spaceId.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (isImportant.present) {
      map['is_important'] = Variable<bool>(isImportant.value);
    }
    if (daysFromNow.present) {
      map['days_from_now'] = Variable<int>(daysFromNow.value);
    }
    if (hour.present) {
      map['hour'] = Variable<int>(hour.value);
    }
    if (minute.present) {
      map['minute'] = Variable<int>(minute.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalSpaceTaskTemplatesCompanion(')
          ..write('id: $id, ')
          ..write('spaceId: $spaceId, ')
          ..write('createdBy: $createdBy, ')
          ..write('name: $name, ')
          ..write('title: $title, ')
          ..write('note: $note, ')
          ..write('isImportant: $isImportant, ')
          ..write('daysFromNow: $daysFromNow, ')
          ..write('hour: $hour, ')
          ..write('minute: $minute, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncOperationsTable extends SyncOperations
    with TableInfo<$SyncOperationsTable, SyncOperation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncOperationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _entityTypeMeta =
      const VerificationMeta('entityType');
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
      'entity_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _entityIdMeta =
      const VerificationMeta('entityId');
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
      'entity_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _operationMeta =
      const VerificationMeta('operation');
  @override
  late final GeneratedColumn<String> operation = GeneratedColumn<String>(
      'operation', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _payloadJsonMeta =
      const VerificationMeta('payloadJson');
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
      'payload_json', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  static const VerificationMeta _retryCountMeta =
      const VerificationMeta('retryCount');
  @override
  late final GeneratedColumn<int> retryCount = GeneratedColumn<int>(
      'retry_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _lastErrorMeta =
      const VerificationMeta('lastError');
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
      'last_error', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        entityType,
        entityId,
        operation,
        payloadJson,
        status,
        retryCount,
        lastError,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_operations';
  @override
  VerificationContext validateIntegrity(Insertable<SyncOperation> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('entity_type')) {
      context.handle(
          _entityTypeMeta,
          entityType.isAcceptableOrUnknown(
              data['entity_type']!, _entityTypeMeta));
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(_entityIdMeta,
          entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta));
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('operation')) {
      context.handle(_operationMeta,
          operation.isAcceptableOrUnknown(data['operation']!, _operationMeta));
    } else if (isInserting) {
      context.missing(_operationMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
          _payloadJsonMeta,
          payloadJson.isAcceptableOrUnknown(
              data['payload_json']!, _payloadJsonMeta));
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('retry_count')) {
      context.handle(
          _retryCountMeta,
          retryCount.isAcceptableOrUnknown(
              data['retry_count']!, _retryCountMeta));
    }
    if (data.containsKey('last_error')) {
      context.handle(_lastErrorMeta,
          lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncOperation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncOperation(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      entityType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entity_type'])!,
      entityId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entity_id'])!,
      operation: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}operation'])!,
      payloadJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payload_json'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      retryCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}retry_count'])!,
      lastError: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}last_error']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $SyncOperationsTable createAlias(String alias) {
    return $SyncOperationsTable(attachedDatabase, alias);
  }
}

class SyncOperation extends DataClass implements Insertable<SyncOperation> {
  final String id;
  final String entityType;
  final String entityId;
  final String operation;
  final String payloadJson;
  final String status;
  final int retryCount;
  final String? lastError;
  final DateTime createdAt;
  final DateTime updatedAt;
  const SyncOperation(
      {required this.id,
      required this.entityType,
      required this.entityId,
      required this.operation,
      required this.payloadJson,
      required this.status,
      required this.retryCount,
      this.lastError,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['entity_type'] = Variable<String>(entityType);
    map['entity_id'] = Variable<String>(entityId);
    map['operation'] = Variable<String>(operation);
    map['payload_json'] = Variable<String>(payloadJson);
    map['status'] = Variable<String>(status);
    map['retry_count'] = Variable<int>(retryCount);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SyncOperationsCompanion toCompanion(bool nullToAbsent) {
    return SyncOperationsCompanion(
      id: Value(id),
      entityType: Value(entityType),
      entityId: Value(entityId),
      operation: Value(operation),
      payloadJson: Value(payloadJson),
      status: Value(status),
      retryCount: Value(retryCount),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory SyncOperation.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncOperation(
      id: serializer.fromJson<String>(json['id']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<String>(json['entityId']),
      operation: serializer.fromJson<String>(json['operation']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      status: serializer.fromJson<String>(json['status']),
      retryCount: serializer.fromJson<int>(json['retryCount']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<String>(entityId),
      'operation': serializer.toJson<String>(operation),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'status': serializer.toJson<String>(status),
      'retryCount': serializer.toJson<int>(retryCount),
      'lastError': serializer.toJson<String?>(lastError),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  SyncOperation copyWith(
          {String? id,
          String? entityType,
          String? entityId,
          String? operation,
          String? payloadJson,
          String? status,
          int? retryCount,
          Value<String?> lastError = const Value.absent(),
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      SyncOperation(
        id: id ?? this.id,
        entityType: entityType ?? this.entityType,
        entityId: entityId ?? this.entityId,
        operation: operation ?? this.operation,
        payloadJson: payloadJson ?? this.payloadJson,
        status: status ?? this.status,
        retryCount: retryCount ?? this.retryCount,
        lastError: lastError.present ? lastError.value : this.lastError,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  SyncOperation copyWithCompanion(SyncOperationsCompanion data) {
    return SyncOperation(
      id: data.id.present ? data.id.value : this.id,
      entityType:
          data.entityType.present ? data.entityType.value : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      operation: data.operation.present ? data.operation.value : this.operation,
      payloadJson:
          data.payloadJson.present ? data.payloadJson.value : this.payloadJson,
      status: data.status.present ? data.status.value : this.status,
      retryCount:
          data.retryCount.present ? data.retryCount.value : this.retryCount,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncOperation(')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('operation: $operation, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('status: $status, ')
          ..write('retryCount: $retryCount, ')
          ..write('lastError: $lastError, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, entityType, entityId, operation,
      payloadJson, status, retryCount, lastError, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncOperation &&
          other.id == this.id &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.operation == this.operation &&
          other.payloadJson == this.payloadJson &&
          other.status == this.status &&
          other.retryCount == this.retryCount &&
          other.lastError == this.lastError &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class SyncOperationsCompanion extends UpdateCompanion<SyncOperation> {
  final Value<String> id;
  final Value<String> entityType;
  final Value<String> entityId;
  final Value<String> operation;
  final Value<String> payloadJson;
  final Value<String> status;
  final Value<int> retryCount;
  final Value<String?> lastError;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const SyncOperationsCompanion({
    this.id = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.operation = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.status = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.lastError = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncOperationsCompanion.insert({
    required String id,
    required String entityType,
    required String entityId,
    required String operation,
    required String payloadJson,
    this.status = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.lastError = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        entityType = Value(entityType),
        entityId = Value(entityId),
        operation = Value(operation),
        payloadJson = Value(payloadJson),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<SyncOperation> custom({
    Expression<String>? id,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<String>? operation,
    Expression<String>? payloadJson,
    Expression<String>? status,
    Expression<int>? retryCount,
    Expression<String>? lastError,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (operation != null) 'operation': operation,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (status != null) 'status': status,
      if (retryCount != null) 'retry_count': retryCount,
      if (lastError != null) 'last_error': lastError,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncOperationsCompanion copyWith(
      {Value<String>? id,
      Value<String>? entityType,
      Value<String>? entityId,
      Value<String>? operation,
      Value<String>? payloadJson,
      Value<String>? status,
      Value<int>? retryCount,
      Value<String?>? lastError,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return SyncOperationsCompanion(
      id: id ?? this.id,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      operation: operation ?? this.operation,
      payloadJson: payloadJson ?? this.payloadJson,
      status: status ?? this.status,
      retryCount: retryCount ?? this.retryCount,
      lastError: lastError ?? this.lastError,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (operation.present) {
      map['operation'] = Variable<String>(operation.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (retryCount.present) {
      map['retry_count'] = Variable<int>(retryCount.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncOperationsCompanion(')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('operation: $operation, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('status: $status, ')
          ..write('retryCount: $retryCount, ')
          ..write('lastError: $lastError, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AiParseCacheEntriesTable extends AiParseCacheEntries
    with TableInfo<$AiParseCacheEntriesTable, AiParseCacheEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AiParseCacheEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _inputHashMeta =
      const VerificationMeta('inputHash');
  @override
  late final GeneratedColumn<String> inputHash = GeneratedColumn<String>(
      'input_hash', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _sourceTextMeta =
      const VerificationMeta('sourceText');
  @override
  late final GeneratedColumn<String> sourceText = GeneratedColumn<String>(
      'source_text', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _resultJsonMeta =
      const VerificationMeta('resultJson');
  @override
  late final GeneratedColumn<String> resultJson = GeneratedColumn<String>(
      'result_json', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _modelMeta = const VerificationMeta('model');
  @override
  late final GeneratedColumn<String> model = GeneratedColumn<String>(
      'model', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _parserVersionMeta =
      const VerificationMeta('parserVersion');
  @override
  late final GeneratedColumn<int> parserVersion = GeneratedColumn<int>(
      'parser_version', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [inputHash, sourceText, resultJson, model, parserVersion, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ai_parse_cache_entries';
  @override
  VerificationContext validateIntegrity(Insertable<AiParseCacheEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('input_hash')) {
      context.handle(_inputHashMeta,
          inputHash.isAcceptableOrUnknown(data['input_hash']!, _inputHashMeta));
    } else if (isInserting) {
      context.missing(_inputHashMeta);
    }
    if (data.containsKey('source_text')) {
      context.handle(
          _sourceTextMeta,
          sourceText.isAcceptableOrUnknown(
              data['source_text']!, _sourceTextMeta));
    } else if (isInserting) {
      context.missing(_sourceTextMeta);
    }
    if (data.containsKey('result_json')) {
      context.handle(
          _resultJsonMeta,
          resultJson.isAcceptableOrUnknown(
              data['result_json']!, _resultJsonMeta));
    } else if (isInserting) {
      context.missing(_resultJsonMeta);
    }
    if (data.containsKey('model')) {
      context.handle(
          _modelMeta, model.isAcceptableOrUnknown(data['model']!, _modelMeta));
    } else if (isInserting) {
      context.missing(_modelMeta);
    }
    if (data.containsKey('parser_version')) {
      context.handle(
          _parserVersionMeta,
          parserVersion.isAcceptableOrUnknown(
              data['parser_version']!, _parserVersionMeta));
    } else if (isInserting) {
      context.missing(_parserVersionMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {inputHash};
  @override
  AiParseCacheEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AiParseCacheEntry(
      inputHash: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}input_hash'])!,
      sourceText: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}source_text'])!,
      resultJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}result_json'])!,
      model: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}model'])!,
      parserVersion: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}parser_version'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $AiParseCacheEntriesTable createAlias(String alias) {
    return $AiParseCacheEntriesTable(attachedDatabase, alias);
  }
}

class AiParseCacheEntry extends DataClass
    implements Insertable<AiParseCacheEntry> {
  final String inputHash;
  final String sourceText;
  final String resultJson;
  final String model;
  final int parserVersion;
  final DateTime createdAt;
  const AiParseCacheEntry(
      {required this.inputHash,
      required this.sourceText,
      required this.resultJson,
      required this.model,
      required this.parserVersion,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['input_hash'] = Variable<String>(inputHash);
    map['source_text'] = Variable<String>(sourceText);
    map['result_json'] = Variable<String>(resultJson);
    map['model'] = Variable<String>(model);
    map['parser_version'] = Variable<int>(parserVersion);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  AiParseCacheEntriesCompanion toCompanion(bool nullToAbsent) {
    return AiParseCacheEntriesCompanion(
      inputHash: Value(inputHash),
      sourceText: Value(sourceText),
      resultJson: Value(resultJson),
      model: Value(model),
      parserVersion: Value(parserVersion),
      createdAt: Value(createdAt),
    );
  }

  factory AiParseCacheEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AiParseCacheEntry(
      inputHash: serializer.fromJson<String>(json['inputHash']),
      sourceText: serializer.fromJson<String>(json['sourceText']),
      resultJson: serializer.fromJson<String>(json['resultJson']),
      model: serializer.fromJson<String>(json['model']),
      parserVersion: serializer.fromJson<int>(json['parserVersion']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'inputHash': serializer.toJson<String>(inputHash),
      'sourceText': serializer.toJson<String>(sourceText),
      'resultJson': serializer.toJson<String>(resultJson),
      'model': serializer.toJson<String>(model),
      'parserVersion': serializer.toJson<int>(parserVersion),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  AiParseCacheEntry copyWith(
          {String? inputHash,
          String? sourceText,
          String? resultJson,
          String? model,
          int? parserVersion,
          DateTime? createdAt}) =>
      AiParseCacheEntry(
        inputHash: inputHash ?? this.inputHash,
        sourceText: sourceText ?? this.sourceText,
        resultJson: resultJson ?? this.resultJson,
        model: model ?? this.model,
        parserVersion: parserVersion ?? this.parserVersion,
        createdAt: createdAt ?? this.createdAt,
      );
  AiParseCacheEntry copyWithCompanion(AiParseCacheEntriesCompanion data) {
    return AiParseCacheEntry(
      inputHash: data.inputHash.present ? data.inputHash.value : this.inputHash,
      sourceText:
          data.sourceText.present ? data.sourceText.value : this.sourceText,
      resultJson:
          data.resultJson.present ? data.resultJson.value : this.resultJson,
      model: data.model.present ? data.model.value : this.model,
      parserVersion: data.parserVersion.present
          ? data.parserVersion.value
          : this.parserVersion,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AiParseCacheEntry(')
          ..write('inputHash: $inputHash, ')
          ..write('sourceText: $sourceText, ')
          ..write('resultJson: $resultJson, ')
          ..write('model: $model, ')
          ..write('parserVersion: $parserVersion, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      inputHash, sourceText, resultJson, model, parserVersion, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AiParseCacheEntry &&
          other.inputHash == this.inputHash &&
          other.sourceText == this.sourceText &&
          other.resultJson == this.resultJson &&
          other.model == this.model &&
          other.parserVersion == this.parserVersion &&
          other.createdAt == this.createdAt);
}

class AiParseCacheEntriesCompanion extends UpdateCompanion<AiParseCacheEntry> {
  final Value<String> inputHash;
  final Value<String> sourceText;
  final Value<String> resultJson;
  final Value<String> model;
  final Value<int> parserVersion;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const AiParseCacheEntriesCompanion({
    this.inputHash = const Value.absent(),
    this.sourceText = const Value.absent(),
    this.resultJson = const Value.absent(),
    this.model = const Value.absent(),
    this.parserVersion = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AiParseCacheEntriesCompanion.insert({
    required String inputHash,
    required String sourceText,
    required String resultJson,
    required String model,
    required int parserVersion,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  })  : inputHash = Value(inputHash),
        sourceText = Value(sourceText),
        resultJson = Value(resultJson),
        model = Value(model),
        parserVersion = Value(parserVersion),
        createdAt = Value(createdAt);
  static Insertable<AiParseCacheEntry> custom({
    Expression<String>? inputHash,
    Expression<String>? sourceText,
    Expression<String>? resultJson,
    Expression<String>? model,
    Expression<int>? parserVersion,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (inputHash != null) 'input_hash': inputHash,
      if (sourceText != null) 'source_text': sourceText,
      if (resultJson != null) 'result_json': resultJson,
      if (model != null) 'model': model,
      if (parserVersion != null) 'parser_version': parserVersion,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AiParseCacheEntriesCompanion copyWith(
      {Value<String>? inputHash,
      Value<String>? sourceText,
      Value<String>? resultJson,
      Value<String>? model,
      Value<int>? parserVersion,
      Value<DateTime>? createdAt,
      Value<int>? rowid}) {
    return AiParseCacheEntriesCompanion(
      inputHash: inputHash ?? this.inputHash,
      sourceText: sourceText ?? this.sourceText,
      resultJson: resultJson ?? this.resultJson,
      model: model ?? this.model,
      parserVersion: parserVersion ?? this.parserVersion,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (inputHash.present) {
      map['input_hash'] = Variable<String>(inputHash.value);
    }
    if (sourceText.present) {
      map['source_text'] = Variable<String>(sourceText.value);
    }
    if (resultJson.present) {
      map['result_json'] = Variable<String>(resultJson.value);
    }
    if (model.present) {
      map['model'] = Variable<String>(model.value);
    }
    if (parserVersion.present) {
      map['parser_version'] = Variable<int>(parserVersion.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AiParseCacheEntriesCompanion(')
          ..write('inputHash: $inputHash, ')
          ..write('sourceText: $sourceText, ')
          ..write('resultJson: $resultJson, ')
          ..write('model: $model, ')
          ..write('parserVersion: $parserVersion, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OcrTextCacheEntriesTable extends OcrTextCacheEntries
    with TableInfo<$OcrTextCacheEntriesTable, OcrTextCacheEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OcrTextCacheEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _imageHashMeta =
      const VerificationMeta('imageHash');
  @override
  late final GeneratedColumn<String> imageHash = GeneratedColumn<String>(
      'image_hash', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _recognizedTextMeta =
      const VerificationMeta('recognizedText');
  @override
  late final GeneratedColumn<String> recognizedText = GeneratedColumn<String>(
      'recognized_text', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [imageHash, recognizedText, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ocr_text_cache_entries';
  @override
  VerificationContext validateIntegrity(Insertable<OcrTextCacheEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('image_hash')) {
      context.handle(_imageHashMeta,
          imageHash.isAcceptableOrUnknown(data['image_hash']!, _imageHashMeta));
    } else if (isInserting) {
      context.missing(_imageHashMeta);
    }
    if (data.containsKey('recognized_text')) {
      context.handle(
          _recognizedTextMeta,
          recognizedText.isAcceptableOrUnknown(
              data['recognized_text']!, _recognizedTextMeta));
    } else if (isInserting) {
      context.missing(_recognizedTextMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {imageHash};
  @override
  OcrTextCacheEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OcrTextCacheEntry(
      imageHash: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}image_hash'])!,
      recognizedText: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}recognized_text'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $OcrTextCacheEntriesTable createAlias(String alias) {
    return $OcrTextCacheEntriesTable(attachedDatabase, alias);
  }
}

class OcrTextCacheEntry extends DataClass
    implements Insertable<OcrTextCacheEntry> {
  final String imageHash;
  final String recognizedText;
  final DateTime createdAt;
  const OcrTextCacheEntry(
      {required this.imageHash,
      required this.recognizedText,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['image_hash'] = Variable<String>(imageHash);
    map['recognized_text'] = Variable<String>(recognizedText);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  OcrTextCacheEntriesCompanion toCompanion(bool nullToAbsent) {
    return OcrTextCacheEntriesCompanion(
      imageHash: Value(imageHash),
      recognizedText: Value(recognizedText),
      createdAt: Value(createdAt),
    );
  }

  factory OcrTextCacheEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OcrTextCacheEntry(
      imageHash: serializer.fromJson<String>(json['imageHash']),
      recognizedText: serializer.fromJson<String>(json['recognizedText']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'imageHash': serializer.toJson<String>(imageHash),
      'recognizedText': serializer.toJson<String>(recognizedText),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  OcrTextCacheEntry copyWith(
          {String? imageHash, String? recognizedText, DateTime? createdAt}) =>
      OcrTextCacheEntry(
        imageHash: imageHash ?? this.imageHash,
        recognizedText: recognizedText ?? this.recognizedText,
        createdAt: createdAt ?? this.createdAt,
      );
  OcrTextCacheEntry copyWithCompanion(OcrTextCacheEntriesCompanion data) {
    return OcrTextCacheEntry(
      imageHash: data.imageHash.present ? data.imageHash.value : this.imageHash,
      recognizedText: data.recognizedText.present
          ? data.recognizedText.value
          : this.recognizedText,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OcrTextCacheEntry(')
          ..write('imageHash: $imageHash, ')
          ..write('recognizedText: $recognizedText, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(imageHash, recognizedText, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OcrTextCacheEntry &&
          other.imageHash == this.imageHash &&
          other.recognizedText == this.recognizedText &&
          other.createdAt == this.createdAt);
}

class OcrTextCacheEntriesCompanion extends UpdateCompanion<OcrTextCacheEntry> {
  final Value<String> imageHash;
  final Value<String> recognizedText;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const OcrTextCacheEntriesCompanion({
    this.imageHash = const Value.absent(),
    this.recognizedText = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OcrTextCacheEntriesCompanion.insert({
    required String imageHash,
    required String recognizedText,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  })  : imageHash = Value(imageHash),
        recognizedText = Value(recognizedText),
        createdAt = Value(createdAt);
  static Insertable<OcrTextCacheEntry> custom({
    Expression<String>? imageHash,
    Expression<String>? recognizedText,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (imageHash != null) 'image_hash': imageHash,
      if (recognizedText != null) 'recognized_text': recognizedText,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OcrTextCacheEntriesCompanion copyWith(
      {Value<String>? imageHash,
      Value<String>? recognizedText,
      Value<DateTime>? createdAt,
      Value<int>? rowid}) {
    return OcrTextCacheEntriesCompanion(
      imageHash: imageHash ?? this.imageHash,
      recognizedText: recognizedText ?? this.recognizedText,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (imageHash.present) {
      map['image_hash'] = Variable<String>(imageHash.value);
    }
    if (recognizedText.present) {
      map['recognized_text'] = Variable<String>(recognizedText.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OcrTextCacheEntriesCompanion(')
          ..write('imageHash: $imageHash, ')
          ..write('recognizedText: $recognizedText, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $LocalTasksTable localTasks = $LocalTasksTable(this);
  late final $LocalCoursesTable localCourses = $LocalCoursesTable(this);
  late final $LocalSourcesTable localSources = $LocalSourcesTable(this);
  late final $LocalRemindersTable localReminders = $LocalRemindersTable(this);
  late final $LocalSpacesTable localSpaces = $LocalSpacesTable(this);
  late final $LocalSpaceMembersTable localSpaceMembers =
      $LocalSpaceMembersTable(this);
  late final $LocalSharedTasksTable localSharedTasks =
      $LocalSharedTasksTable(this);
  late final $LocalSharedTaskReceiptsTable localSharedTaskReceipts =
      $LocalSharedTaskReceiptsTable(this);
  late final $LocalSharedTaskUpdateEventsTable localSharedTaskUpdateEvents =
      $LocalSharedTaskUpdateEventsTable(this);
  late final $LocalSpaceTaskTemplatesTable localSpaceTaskTemplates =
      $LocalSpaceTaskTemplatesTable(this);
  late final $SyncOperationsTable syncOperations = $SyncOperationsTable(this);
  late final $AiParseCacheEntriesTable aiParseCacheEntries =
      $AiParseCacheEntriesTable(this);
  late final $OcrTextCacheEntriesTable ocrTextCacheEntries =
      $OcrTextCacheEntriesTable(this);
  late final Index localTasksDeletedDueIdx = Index(
      'local_tasks_deleted_due_idx',
      'CREATE INDEX local_tasks_deleted_due_idx ON local_tasks (deleted_at, due_at)');
  late final Index localTasksCompletedDueIdx = Index(
      'local_tasks_completed_due_idx',
      'CREATE INDEX local_tasks_completed_due_idx ON local_tasks (is_completed, due_at)');
  late final Index localSpaceMembersSpaceStatusIdx = Index(
      'local_space_members_space_status_idx',
      'CREATE INDEX local_space_members_space_status_idx ON local_space_members (space_id, status)');
  late final Index localSpaceMembersUserStatusIdx = Index(
      'local_space_members_user_status_idx',
      'CREATE INDEX local_space_members_user_status_idx ON local_space_members (user_id, status)');
  late final Index localSharedTasksSpaceDeletedDueIdx = Index(
      'local_shared_tasks_space_deleted_due_idx',
      'CREATE INDEX local_shared_tasks_space_deleted_due_idx ON local_shared_tasks (space_id, deleted_at, due_at)');
  late final Index localSpaceTaskTemplatesSpaceUpdatedIdx = Index(
      'local_space_task_templates_space_updated_idx',
      'CREATE INDEX local_space_task_templates_space_updated_idx ON local_space_task_templates (space_id, updated_at)');
  late final Index syncOperationsStatusCreatedIdx = Index(
      'sync_operations_status_created_idx',
      'CREATE INDEX sync_operations_status_created_idx ON sync_operations (status, created_at)');
  late final Index syncOperationsEntityOperationStatusCreatedIdx = Index(
      'sync_operations_entity_operation_status_created_idx',
      'CREATE INDEX sync_operations_entity_operation_status_created_idx ON sync_operations (entity_type, entity_id, operation, status, created_at)');
  late final TaskDao taskDao = TaskDao(this as AppDatabase);
  late final CourseDao courseDao = CourseDao(this as AppDatabase);
  late final SourceDao sourceDao = SourceDao(this as AppDatabase);
  late final ReminderDao reminderDao = ReminderDao(this as AppDatabase);
  late final SpaceDao spaceDao = SpaceDao(this as AppDatabase);
  late final SharedTaskDao sharedTaskDao = SharedTaskDao(this as AppDatabase);
  late final SpaceTaskTemplateDao spaceTaskTemplateDao =
      SpaceTaskTemplateDao(this as AppDatabase);
  late final SyncOperationDao syncOperationDao =
      SyncOperationDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        localTasks,
        localCourses,
        localSources,
        localReminders,
        localSpaces,
        localSpaceMembers,
        localSharedTasks,
        localSharedTaskReceipts,
        localSharedTaskUpdateEvents,
        localSpaceTaskTemplates,
        syncOperations,
        aiParseCacheEntries,
        ocrTextCacheEntries,
        localTasksDeletedDueIdx,
        localTasksCompletedDueIdx,
        localSpaceMembersSpaceStatusIdx,
        localSpaceMembersUserStatusIdx,
        localSharedTasksSpaceDeletedDueIdx,
        localSpaceTaskTemplatesSpaceUpdatedIdx,
        syncOperationsStatusCreatedIdx,
        syncOperationsEntityOperationStatusCreatedIdx
      ];
}

typedef $$LocalTasksTableCreateCompanionBuilder = LocalTasksCompanion Function({
  required String id,
  required String userId,
  required String title,
  required DateTime dueAt,
  Value<String?> courseId,
  Value<String> courseName,
  Value<bool> isImportant,
  Value<bool> isCompleted,
  Value<String> status,
  Value<DateTime?> completedAt,
  Value<String?> note,
  Value<String?> sourceText,
  Value<String?> sourceId,
  Value<String?> sharedTaskId,
  Value<String?> spaceId,
  Value<String?> recurrenceRule,
  Value<String?> recurrenceSourceTaskId,
  Value<String> checklistItems,
  Value<DateTime?> deletedAt,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$LocalTasksTableUpdateCompanionBuilder = LocalTasksCompanion Function({
  Value<String> id,
  Value<String> userId,
  Value<String> title,
  Value<DateTime> dueAt,
  Value<String?> courseId,
  Value<String> courseName,
  Value<bool> isImportant,
  Value<bool> isCompleted,
  Value<String> status,
  Value<DateTime?> completedAt,
  Value<String?> note,
  Value<String?> sourceText,
  Value<String?> sourceId,
  Value<String?> sharedTaskId,
  Value<String?> spaceId,
  Value<String?> recurrenceRule,
  Value<String?> recurrenceSourceTaskId,
  Value<String> checklistItems,
  Value<DateTime?> deletedAt,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$LocalTasksTableFilterComposer
    extends Composer<_$AppDatabase, $LocalTasksTable> {
  $$LocalTasksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get dueAt => $composableBuilder(
      column: $table.dueAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get courseId => $composableBuilder(
      column: $table.courseId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get courseName => $composableBuilder(
      column: $table.courseName, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isImportant => $composableBuilder(
      column: $table.isImportant, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isCompleted => $composableBuilder(
      column: $table.isCompleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
      column: $table.completedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sourceText => $composableBuilder(
      column: $table.sourceText, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sourceId => $composableBuilder(
      column: $table.sourceId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sharedTaskId => $composableBuilder(
      column: $table.sharedTaskId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get spaceId => $composableBuilder(
      column: $table.spaceId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get recurrenceRule => $composableBuilder(
      column: $table.recurrenceRule,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get recurrenceSourceTaskId => $composableBuilder(
      column: $table.recurrenceSourceTaskId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get checklistItems => $composableBuilder(
      column: $table.checklistItems,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$LocalTasksTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalTasksTable> {
  $$LocalTasksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get dueAt => $composableBuilder(
      column: $table.dueAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get courseId => $composableBuilder(
      column: $table.courseId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get courseName => $composableBuilder(
      column: $table.courseName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isImportant => $composableBuilder(
      column: $table.isImportant, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isCompleted => $composableBuilder(
      column: $table.isCompleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
      column: $table.completedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sourceText => $composableBuilder(
      column: $table.sourceText, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sourceId => $composableBuilder(
      column: $table.sourceId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sharedTaskId => $composableBuilder(
      column: $table.sharedTaskId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get spaceId => $composableBuilder(
      column: $table.spaceId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get recurrenceRule => $composableBuilder(
      column: $table.recurrenceRule,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get recurrenceSourceTaskId => $composableBuilder(
      column: $table.recurrenceSourceTaskId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get checklistItems => $composableBuilder(
      column: $table.checklistItems,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$LocalTasksTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalTasksTable> {
  $$LocalTasksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<DateTime> get dueAt =>
      $composableBuilder(column: $table.dueAt, builder: (column) => column);

  GeneratedColumn<String> get courseId =>
      $composableBuilder(column: $table.courseId, builder: (column) => column);

  GeneratedColumn<String> get courseName => $composableBuilder(
      column: $table.courseName, builder: (column) => column);

  GeneratedColumn<bool> get isImportant => $composableBuilder(
      column: $table.isImportant, builder: (column) => column);

  GeneratedColumn<bool> get isCompleted => $composableBuilder(
      column: $table.isCompleted, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
      column: $table.completedAt, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get sourceText => $composableBuilder(
      column: $table.sourceText, builder: (column) => column);

  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<String> get sharedTaskId => $composableBuilder(
      column: $table.sharedTaskId, builder: (column) => column);

  GeneratedColumn<String> get spaceId =>
      $composableBuilder(column: $table.spaceId, builder: (column) => column);

  GeneratedColumn<String> get recurrenceRule => $composableBuilder(
      column: $table.recurrenceRule, builder: (column) => column);

  GeneratedColumn<String> get recurrenceSourceTaskId => $composableBuilder(
      column: $table.recurrenceSourceTaskId, builder: (column) => column);

  GeneratedColumn<String> get checklistItems => $composableBuilder(
      column: $table.checklistItems, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$LocalTasksTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LocalTasksTable,
    LocalTask,
    $$LocalTasksTableFilterComposer,
    $$LocalTasksTableOrderingComposer,
    $$LocalTasksTableAnnotationComposer,
    $$LocalTasksTableCreateCompanionBuilder,
    $$LocalTasksTableUpdateCompanionBuilder,
    (LocalTask, BaseReferences<_$AppDatabase, $LocalTasksTable, LocalTask>),
    LocalTask,
    PrefetchHooks Function()> {
  $$LocalTasksTableTableManager(_$AppDatabase db, $LocalTasksTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalTasksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalTasksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalTasksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> userId = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<DateTime> dueAt = const Value.absent(),
            Value<String?> courseId = const Value.absent(),
            Value<String> courseName = const Value.absent(),
            Value<bool> isImportant = const Value.absent(),
            Value<bool> isCompleted = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<DateTime?> completedAt = const Value.absent(),
            Value<String?> note = const Value.absent(),
            Value<String?> sourceText = const Value.absent(),
            Value<String?> sourceId = const Value.absent(),
            Value<String?> sharedTaskId = const Value.absent(),
            Value<String?> spaceId = const Value.absent(),
            Value<String?> recurrenceRule = const Value.absent(),
            Value<String?> recurrenceSourceTaskId = const Value.absent(),
            Value<String> checklistItems = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalTasksCompanion(
            id: id,
            userId: userId,
            title: title,
            dueAt: dueAt,
            courseId: courseId,
            courseName: courseName,
            isImportant: isImportant,
            isCompleted: isCompleted,
            status: status,
            completedAt: completedAt,
            note: note,
            sourceText: sourceText,
            sourceId: sourceId,
            sharedTaskId: sharedTaskId,
            spaceId: spaceId,
            recurrenceRule: recurrenceRule,
            recurrenceSourceTaskId: recurrenceSourceTaskId,
            checklistItems: checklistItems,
            deletedAt: deletedAt,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String userId,
            required String title,
            required DateTime dueAt,
            Value<String?> courseId = const Value.absent(),
            Value<String> courseName = const Value.absent(),
            Value<bool> isImportant = const Value.absent(),
            Value<bool> isCompleted = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<DateTime?> completedAt = const Value.absent(),
            Value<String?> note = const Value.absent(),
            Value<String?> sourceText = const Value.absent(),
            Value<String?> sourceId = const Value.absent(),
            Value<String?> sharedTaskId = const Value.absent(),
            Value<String?> spaceId = const Value.absent(),
            Value<String?> recurrenceRule = const Value.absent(),
            Value<String?> recurrenceSourceTaskId = const Value.absent(),
            Value<String> checklistItems = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            required DateTime createdAt,
            required DateTime updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalTasksCompanion.insert(
            id: id,
            userId: userId,
            title: title,
            dueAt: dueAt,
            courseId: courseId,
            courseName: courseName,
            isImportant: isImportant,
            isCompleted: isCompleted,
            status: status,
            completedAt: completedAt,
            note: note,
            sourceText: sourceText,
            sourceId: sourceId,
            sharedTaskId: sharedTaskId,
            spaceId: spaceId,
            recurrenceRule: recurrenceRule,
            recurrenceSourceTaskId: recurrenceSourceTaskId,
            checklistItems: checklistItems,
            deletedAt: deletedAt,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LocalTasksTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $LocalTasksTable,
    LocalTask,
    $$LocalTasksTableFilterComposer,
    $$LocalTasksTableOrderingComposer,
    $$LocalTasksTableAnnotationComposer,
    $$LocalTasksTableCreateCompanionBuilder,
    $$LocalTasksTableUpdateCompanionBuilder,
    (LocalTask, BaseReferences<_$AppDatabase, $LocalTasksTable, LocalTask>),
    LocalTask,
    PrefetchHooks Function()>;
typedef $$LocalCoursesTableCreateCompanionBuilder = LocalCoursesCompanion
    Function({
  required String id,
  required String userId,
  required String name,
  required String colorHex,
  Value<int> activeTaskCount,
  Value<DateTime?> deletedAt,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$LocalCoursesTableUpdateCompanionBuilder = LocalCoursesCompanion
    Function({
  Value<String> id,
  Value<String> userId,
  Value<String> name,
  Value<String> colorHex,
  Value<int> activeTaskCount,
  Value<DateTime?> deletedAt,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$LocalCoursesTableFilterComposer
    extends Composer<_$AppDatabase, $LocalCoursesTable> {
  $$LocalCoursesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get colorHex => $composableBuilder(
      column: $table.colorHex, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get activeTaskCount => $composableBuilder(
      column: $table.activeTaskCount,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$LocalCoursesTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalCoursesTable> {
  $$LocalCoursesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get colorHex => $composableBuilder(
      column: $table.colorHex, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get activeTaskCount => $composableBuilder(
      column: $table.activeTaskCount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$LocalCoursesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalCoursesTable> {
  $$LocalCoursesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get colorHex =>
      $composableBuilder(column: $table.colorHex, builder: (column) => column);

  GeneratedColumn<int> get activeTaskCount => $composableBuilder(
      column: $table.activeTaskCount, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$LocalCoursesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LocalCoursesTable,
    LocalCourse,
    $$LocalCoursesTableFilterComposer,
    $$LocalCoursesTableOrderingComposer,
    $$LocalCoursesTableAnnotationComposer,
    $$LocalCoursesTableCreateCompanionBuilder,
    $$LocalCoursesTableUpdateCompanionBuilder,
    (
      LocalCourse,
      BaseReferences<_$AppDatabase, $LocalCoursesTable, LocalCourse>
    ),
    LocalCourse,
    PrefetchHooks Function()> {
  $$LocalCoursesTableTableManager(_$AppDatabase db, $LocalCoursesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalCoursesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalCoursesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalCoursesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> userId = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> colorHex = const Value.absent(),
            Value<int> activeTaskCount = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalCoursesCompanion(
            id: id,
            userId: userId,
            name: name,
            colorHex: colorHex,
            activeTaskCount: activeTaskCount,
            deletedAt: deletedAt,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String userId,
            required String name,
            required String colorHex,
            Value<int> activeTaskCount = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            required DateTime createdAt,
            required DateTime updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalCoursesCompanion.insert(
            id: id,
            userId: userId,
            name: name,
            colorHex: colorHex,
            activeTaskCount: activeTaskCount,
            deletedAt: deletedAt,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LocalCoursesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $LocalCoursesTable,
    LocalCourse,
    $$LocalCoursesTableFilterComposer,
    $$LocalCoursesTableOrderingComposer,
    $$LocalCoursesTableAnnotationComposer,
    $$LocalCoursesTableCreateCompanionBuilder,
    $$LocalCoursesTableUpdateCompanionBuilder,
    (
      LocalCourse,
      BaseReferences<_$AppDatabase, $LocalCoursesTable, LocalCourse>
    ),
    LocalCourse,
    PrefetchHooks Function()>;
typedef $$LocalSourcesTableCreateCompanionBuilder = LocalSourcesCompanion
    Function({
  required String id,
  required String userId,
  required String sourceType,
  Value<String?> rawText,
  Value<String?> sourceSummary,
  Value<bool> saveRawText,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$LocalSourcesTableUpdateCompanionBuilder = LocalSourcesCompanion
    Function({
  Value<String> id,
  Value<String> userId,
  Value<String> sourceType,
  Value<String?> rawText,
  Value<String?> sourceSummary,
  Value<bool> saveRawText,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$LocalSourcesTableFilterComposer
    extends Composer<_$AppDatabase, $LocalSourcesTable> {
  $$LocalSourcesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sourceType => $composableBuilder(
      column: $table.sourceType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get rawText => $composableBuilder(
      column: $table.rawText, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sourceSummary => $composableBuilder(
      column: $table.sourceSummary, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get saveRawText => $composableBuilder(
      column: $table.saveRawText, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$LocalSourcesTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalSourcesTable> {
  $$LocalSourcesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sourceType => $composableBuilder(
      column: $table.sourceType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get rawText => $composableBuilder(
      column: $table.rawText, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sourceSummary => $composableBuilder(
      column: $table.sourceSummary,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get saveRawText => $composableBuilder(
      column: $table.saveRawText, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$LocalSourcesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalSourcesTable> {
  $$LocalSourcesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get sourceType => $composableBuilder(
      column: $table.sourceType, builder: (column) => column);

  GeneratedColumn<String> get rawText =>
      $composableBuilder(column: $table.rawText, builder: (column) => column);

  GeneratedColumn<String> get sourceSummary => $composableBuilder(
      column: $table.sourceSummary, builder: (column) => column);

  GeneratedColumn<bool> get saveRawText => $composableBuilder(
      column: $table.saveRawText, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$LocalSourcesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LocalSourcesTable,
    LocalSource,
    $$LocalSourcesTableFilterComposer,
    $$LocalSourcesTableOrderingComposer,
    $$LocalSourcesTableAnnotationComposer,
    $$LocalSourcesTableCreateCompanionBuilder,
    $$LocalSourcesTableUpdateCompanionBuilder,
    (
      LocalSource,
      BaseReferences<_$AppDatabase, $LocalSourcesTable, LocalSource>
    ),
    LocalSource,
    PrefetchHooks Function()> {
  $$LocalSourcesTableTableManager(_$AppDatabase db, $LocalSourcesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalSourcesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalSourcesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalSourcesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> userId = const Value.absent(),
            Value<String> sourceType = const Value.absent(),
            Value<String?> rawText = const Value.absent(),
            Value<String?> sourceSummary = const Value.absent(),
            Value<bool> saveRawText = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalSourcesCompanion(
            id: id,
            userId: userId,
            sourceType: sourceType,
            rawText: rawText,
            sourceSummary: sourceSummary,
            saveRawText: saveRawText,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String userId,
            required String sourceType,
            Value<String?> rawText = const Value.absent(),
            Value<String?> sourceSummary = const Value.absent(),
            Value<bool> saveRawText = const Value.absent(),
            required DateTime createdAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalSourcesCompanion.insert(
            id: id,
            userId: userId,
            sourceType: sourceType,
            rawText: rawText,
            sourceSummary: sourceSummary,
            saveRawText: saveRawText,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LocalSourcesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $LocalSourcesTable,
    LocalSource,
    $$LocalSourcesTableFilterComposer,
    $$LocalSourcesTableOrderingComposer,
    $$LocalSourcesTableAnnotationComposer,
    $$LocalSourcesTableCreateCompanionBuilder,
    $$LocalSourcesTableUpdateCompanionBuilder,
    (
      LocalSource,
      BaseReferences<_$AppDatabase, $LocalSourcesTable, LocalSource>
    ),
    LocalSource,
    PrefetchHooks Function()>;
typedef $$LocalRemindersTableCreateCompanionBuilder = LocalRemindersCompanion
    Function({
  required String id,
  required String taskId,
  required String userId,
  required DateTime remindAt,
  required String reminderType,
  required int notificationId,
  Value<bool> isScheduled,
  Value<int> rowid,
});
typedef $$LocalRemindersTableUpdateCompanionBuilder = LocalRemindersCompanion
    Function({
  Value<String> id,
  Value<String> taskId,
  Value<String> userId,
  Value<DateTime> remindAt,
  Value<String> reminderType,
  Value<int> notificationId,
  Value<bool> isScheduled,
  Value<int> rowid,
});

class $$LocalRemindersTableFilterComposer
    extends Composer<_$AppDatabase, $LocalRemindersTable> {
  $$LocalRemindersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get taskId => $composableBuilder(
      column: $table.taskId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get remindAt => $composableBuilder(
      column: $table.remindAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get reminderType => $composableBuilder(
      column: $table.reminderType, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get notificationId => $composableBuilder(
      column: $table.notificationId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isScheduled => $composableBuilder(
      column: $table.isScheduled, builder: (column) => ColumnFilters(column));
}

class $$LocalRemindersTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalRemindersTable> {
  $$LocalRemindersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get taskId => $composableBuilder(
      column: $table.taskId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get remindAt => $composableBuilder(
      column: $table.remindAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reminderType => $composableBuilder(
      column: $table.reminderType,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get notificationId => $composableBuilder(
      column: $table.notificationId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isScheduled => $composableBuilder(
      column: $table.isScheduled, builder: (column) => ColumnOrderings(column));
}

class $$LocalRemindersTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalRemindersTable> {
  $$LocalRemindersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get taskId =>
      $composableBuilder(column: $table.taskId, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<DateTime> get remindAt =>
      $composableBuilder(column: $table.remindAt, builder: (column) => column);

  GeneratedColumn<String> get reminderType => $composableBuilder(
      column: $table.reminderType, builder: (column) => column);

  GeneratedColumn<int> get notificationId => $composableBuilder(
      column: $table.notificationId, builder: (column) => column);

  GeneratedColumn<bool> get isScheduled => $composableBuilder(
      column: $table.isScheduled, builder: (column) => column);
}

class $$LocalRemindersTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LocalRemindersTable,
    LocalReminder,
    $$LocalRemindersTableFilterComposer,
    $$LocalRemindersTableOrderingComposer,
    $$LocalRemindersTableAnnotationComposer,
    $$LocalRemindersTableCreateCompanionBuilder,
    $$LocalRemindersTableUpdateCompanionBuilder,
    (
      LocalReminder,
      BaseReferences<_$AppDatabase, $LocalRemindersTable, LocalReminder>
    ),
    LocalReminder,
    PrefetchHooks Function()> {
  $$LocalRemindersTableTableManager(
      _$AppDatabase db, $LocalRemindersTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalRemindersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalRemindersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalRemindersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> taskId = const Value.absent(),
            Value<String> userId = const Value.absent(),
            Value<DateTime> remindAt = const Value.absent(),
            Value<String> reminderType = const Value.absent(),
            Value<int> notificationId = const Value.absent(),
            Value<bool> isScheduled = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalRemindersCompanion(
            id: id,
            taskId: taskId,
            userId: userId,
            remindAt: remindAt,
            reminderType: reminderType,
            notificationId: notificationId,
            isScheduled: isScheduled,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String taskId,
            required String userId,
            required DateTime remindAt,
            required String reminderType,
            required int notificationId,
            Value<bool> isScheduled = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalRemindersCompanion.insert(
            id: id,
            taskId: taskId,
            userId: userId,
            remindAt: remindAt,
            reminderType: reminderType,
            notificationId: notificationId,
            isScheduled: isScheduled,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LocalRemindersTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $LocalRemindersTable,
    LocalReminder,
    $$LocalRemindersTableFilterComposer,
    $$LocalRemindersTableOrderingComposer,
    $$LocalRemindersTableAnnotationComposer,
    $$LocalRemindersTableCreateCompanionBuilder,
    $$LocalRemindersTableUpdateCompanionBuilder,
    (
      LocalReminder,
      BaseReferences<_$AppDatabase, $LocalRemindersTable, LocalReminder>
    ),
    LocalReminder,
    PrefetchHooks Function()>;
typedef $$LocalSpacesTableCreateCompanionBuilder = LocalSpacesCompanion
    Function({
  required String id,
  required String name,
  required String type,
  Value<String?> ownerId,
  Value<String?> inviteCode,
  Value<int> memberCount,
  Value<DateTime?> deletedAt,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$LocalSpacesTableUpdateCompanionBuilder = LocalSpacesCompanion
    Function({
  Value<String> id,
  Value<String> name,
  Value<String> type,
  Value<String?> ownerId,
  Value<String?> inviteCode,
  Value<int> memberCount,
  Value<DateTime?> deletedAt,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$LocalSpacesTableFilterComposer
    extends Composer<_$AppDatabase, $LocalSpacesTable> {
  $$LocalSpacesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get ownerId => $composableBuilder(
      column: $table.ownerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get inviteCode => $composableBuilder(
      column: $table.inviteCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get memberCount => $composableBuilder(
      column: $table.memberCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$LocalSpacesTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalSpacesTable> {
  $$LocalSpacesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get ownerId => $composableBuilder(
      column: $table.ownerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get inviteCode => $composableBuilder(
      column: $table.inviteCode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get memberCount => $composableBuilder(
      column: $table.memberCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$LocalSpacesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalSpacesTable> {
  $$LocalSpacesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get inviteCode => $composableBuilder(
      column: $table.inviteCode, builder: (column) => column);

  GeneratedColumn<int> get memberCount => $composableBuilder(
      column: $table.memberCount, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$LocalSpacesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LocalSpacesTable,
    LocalSpace,
    $$LocalSpacesTableFilterComposer,
    $$LocalSpacesTableOrderingComposer,
    $$LocalSpacesTableAnnotationComposer,
    $$LocalSpacesTableCreateCompanionBuilder,
    $$LocalSpacesTableUpdateCompanionBuilder,
    (LocalSpace, BaseReferences<_$AppDatabase, $LocalSpacesTable, LocalSpace>),
    LocalSpace,
    PrefetchHooks Function()> {
  $$LocalSpacesTableTableManager(_$AppDatabase db, $LocalSpacesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalSpacesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalSpacesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalSpacesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<String?> ownerId = const Value.absent(),
            Value<String?> inviteCode = const Value.absent(),
            Value<int> memberCount = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalSpacesCompanion(
            id: id,
            name: name,
            type: type,
            ownerId: ownerId,
            inviteCode: inviteCode,
            memberCount: memberCount,
            deletedAt: deletedAt,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String name,
            required String type,
            Value<String?> ownerId = const Value.absent(),
            Value<String?> inviteCode = const Value.absent(),
            Value<int> memberCount = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            required DateTime createdAt,
            required DateTime updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalSpacesCompanion.insert(
            id: id,
            name: name,
            type: type,
            ownerId: ownerId,
            inviteCode: inviteCode,
            memberCount: memberCount,
            deletedAt: deletedAt,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LocalSpacesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $LocalSpacesTable,
    LocalSpace,
    $$LocalSpacesTableFilterComposer,
    $$LocalSpacesTableOrderingComposer,
    $$LocalSpacesTableAnnotationComposer,
    $$LocalSpacesTableCreateCompanionBuilder,
    $$LocalSpacesTableUpdateCompanionBuilder,
    (LocalSpace, BaseReferences<_$AppDatabase, $LocalSpacesTable, LocalSpace>),
    LocalSpace,
    PrefetchHooks Function()>;
typedef $$LocalSpaceMembersTableCreateCompanionBuilder
    = LocalSpaceMembersCompanion Function({
  required String id,
  required String spaceId,
  required String userId,
  required String role,
  Value<String> status,
  Value<String?> displayName,
  Value<String?> avatarUrl,
  required DateTime joinedAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> pinnedAt,
  Value<String?> approvedBy,
  Value<DateTime?> approvedAt,
  Value<String?> removedBy,
  Value<DateTime?> removedAt,
  Value<int> rowid,
});
typedef $$LocalSpaceMembersTableUpdateCompanionBuilder
    = LocalSpaceMembersCompanion Function({
  Value<String> id,
  Value<String> spaceId,
  Value<String> userId,
  Value<String> role,
  Value<String> status,
  Value<String?> displayName,
  Value<String?> avatarUrl,
  Value<DateTime> joinedAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> pinnedAt,
  Value<String?> approvedBy,
  Value<DateTime?> approvedAt,
  Value<String?> removedBy,
  Value<DateTime?> removedAt,
  Value<int> rowid,
});

class $$LocalSpaceMembersTableFilterComposer
    extends Composer<_$AppDatabase, $LocalSpaceMembersTable> {
  $$LocalSpaceMembersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get spaceId => $composableBuilder(
      column: $table.spaceId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get role => $composableBuilder(
      column: $table.role, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get displayName => $composableBuilder(
      column: $table.displayName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get avatarUrl => $composableBuilder(
      column: $table.avatarUrl, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get joinedAt => $composableBuilder(
      column: $table.joinedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get pinnedAt => $composableBuilder(
      column: $table.pinnedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get approvedBy => $composableBuilder(
      column: $table.approvedBy, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get approvedAt => $composableBuilder(
      column: $table.approvedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get removedBy => $composableBuilder(
      column: $table.removedBy, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get removedAt => $composableBuilder(
      column: $table.removedAt, builder: (column) => ColumnFilters(column));
}

class $$LocalSpaceMembersTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalSpaceMembersTable> {
  $$LocalSpaceMembersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get spaceId => $composableBuilder(
      column: $table.spaceId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get role => $composableBuilder(
      column: $table.role, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get displayName => $composableBuilder(
      column: $table.displayName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get avatarUrl => $composableBuilder(
      column: $table.avatarUrl, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get joinedAt => $composableBuilder(
      column: $table.joinedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get pinnedAt => $composableBuilder(
      column: $table.pinnedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get approvedBy => $composableBuilder(
      column: $table.approvedBy, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get approvedAt => $composableBuilder(
      column: $table.approvedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get removedBy => $composableBuilder(
      column: $table.removedBy, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get removedAt => $composableBuilder(
      column: $table.removedAt, builder: (column) => ColumnOrderings(column));
}

class $$LocalSpaceMembersTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalSpaceMembersTable> {
  $$LocalSpaceMembersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get spaceId =>
      $composableBuilder(column: $table.spaceId, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
      column: $table.displayName, builder: (column) => column);

  GeneratedColumn<String> get avatarUrl =>
      $composableBuilder(column: $table.avatarUrl, builder: (column) => column);

  GeneratedColumn<DateTime> get joinedAt =>
      $composableBuilder(column: $table.joinedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get pinnedAt =>
      $composableBuilder(column: $table.pinnedAt, builder: (column) => column);

  GeneratedColumn<String> get approvedBy => $composableBuilder(
      column: $table.approvedBy, builder: (column) => column);

  GeneratedColumn<DateTime> get approvedAt => $composableBuilder(
      column: $table.approvedAt, builder: (column) => column);

  GeneratedColumn<String> get removedBy =>
      $composableBuilder(column: $table.removedBy, builder: (column) => column);

  GeneratedColumn<DateTime> get removedAt =>
      $composableBuilder(column: $table.removedAt, builder: (column) => column);
}

class $$LocalSpaceMembersTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LocalSpaceMembersTable,
    LocalSpaceMember,
    $$LocalSpaceMembersTableFilterComposer,
    $$LocalSpaceMembersTableOrderingComposer,
    $$LocalSpaceMembersTableAnnotationComposer,
    $$LocalSpaceMembersTableCreateCompanionBuilder,
    $$LocalSpaceMembersTableUpdateCompanionBuilder,
    (
      LocalSpaceMember,
      BaseReferences<_$AppDatabase, $LocalSpaceMembersTable, LocalSpaceMember>
    ),
    LocalSpaceMember,
    PrefetchHooks Function()> {
  $$LocalSpaceMembersTableTableManager(
      _$AppDatabase db, $LocalSpaceMembersTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalSpaceMembersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalSpaceMembersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalSpaceMembersTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> spaceId = const Value.absent(),
            Value<String> userId = const Value.absent(),
            Value<String> role = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> displayName = const Value.absent(),
            Value<String?> avatarUrl = const Value.absent(),
            Value<DateTime> joinedAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> pinnedAt = const Value.absent(),
            Value<String?> approvedBy = const Value.absent(),
            Value<DateTime?> approvedAt = const Value.absent(),
            Value<String?> removedBy = const Value.absent(),
            Value<DateTime?> removedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalSpaceMembersCompanion(
            id: id,
            spaceId: spaceId,
            userId: userId,
            role: role,
            status: status,
            displayName: displayName,
            avatarUrl: avatarUrl,
            joinedAt: joinedAt,
            updatedAt: updatedAt,
            pinnedAt: pinnedAt,
            approvedBy: approvedBy,
            approvedAt: approvedAt,
            removedBy: removedBy,
            removedAt: removedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String spaceId,
            required String userId,
            required String role,
            Value<String> status = const Value.absent(),
            Value<String?> displayName = const Value.absent(),
            Value<String?> avatarUrl = const Value.absent(),
            required DateTime joinedAt,
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> pinnedAt = const Value.absent(),
            Value<String?> approvedBy = const Value.absent(),
            Value<DateTime?> approvedAt = const Value.absent(),
            Value<String?> removedBy = const Value.absent(),
            Value<DateTime?> removedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalSpaceMembersCompanion.insert(
            id: id,
            spaceId: spaceId,
            userId: userId,
            role: role,
            status: status,
            displayName: displayName,
            avatarUrl: avatarUrl,
            joinedAt: joinedAt,
            updatedAt: updatedAt,
            pinnedAt: pinnedAt,
            approvedBy: approvedBy,
            approvedAt: approvedAt,
            removedBy: removedBy,
            removedAt: removedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LocalSpaceMembersTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $LocalSpaceMembersTable,
    LocalSpaceMember,
    $$LocalSpaceMembersTableFilterComposer,
    $$LocalSpaceMembersTableOrderingComposer,
    $$LocalSpaceMembersTableAnnotationComposer,
    $$LocalSpaceMembersTableCreateCompanionBuilder,
    $$LocalSpaceMembersTableUpdateCompanionBuilder,
    (
      LocalSpaceMember,
      BaseReferences<_$AppDatabase, $LocalSpaceMembersTable, LocalSpaceMember>
    ),
    LocalSpaceMember,
    PrefetchHooks Function()>;
typedef $$LocalSharedTasksTableCreateCompanionBuilder
    = LocalSharedTasksCompanion Function({
  required String id,
  required String title,
  required String spaceId,
  required DateTime dueAt,
  Value<bool> isImportant,
  Value<String?> note,
  Value<String?> sourceText,
  Value<bool> sourceVisible,
  required String createdBy,
  Value<String?> assigneeId,
  Value<String> status,
  Value<String?> postedBy,
  Value<String?> updatedBy,
  Value<DateTime?> deletedAt,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$LocalSharedTasksTableUpdateCompanionBuilder
    = LocalSharedTasksCompanion Function({
  Value<String> id,
  Value<String> title,
  Value<String> spaceId,
  Value<DateTime> dueAt,
  Value<bool> isImportant,
  Value<String?> note,
  Value<String?> sourceText,
  Value<bool> sourceVisible,
  Value<String> createdBy,
  Value<String?> assigneeId,
  Value<String> status,
  Value<String?> postedBy,
  Value<String?> updatedBy,
  Value<DateTime?> deletedAt,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$LocalSharedTasksTableFilterComposer
    extends Composer<_$AppDatabase, $LocalSharedTasksTable> {
  $$LocalSharedTasksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get spaceId => $composableBuilder(
      column: $table.spaceId, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get dueAt => $composableBuilder(
      column: $table.dueAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isImportant => $composableBuilder(
      column: $table.isImportant, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sourceText => $composableBuilder(
      column: $table.sourceText, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get sourceVisible => $composableBuilder(
      column: $table.sourceVisible, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get createdBy => $composableBuilder(
      column: $table.createdBy, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get assigneeId => $composableBuilder(
      column: $table.assigneeId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get postedBy => $composableBuilder(
      column: $table.postedBy, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get updatedBy => $composableBuilder(
      column: $table.updatedBy, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$LocalSharedTasksTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalSharedTasksTable> {
  $$LocalSharedTasksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get spaceId => $composableBuilder(
      column: $table.spaceId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get dueAt => $composableBuilder(
      column: $table.dueAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isImportant => $composableBuilder(
      column: $table.isImportant, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sourceText => $composableBuilder(
      column: $table.sourceText, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get sourceVisible => $composableBuilder(
      column: $table.sourceVisible,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get createdBy => $composableBuilder(
      column: $table.createdBy, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get assigneeId => $composableBuilder(
      column: $table.assigneeId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get postedBy => $composableBuilder(
      column: $table.postedBy, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get updatedBy => $composableBuilder(
      column: $table.updatedBy, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$LocalSharedTasksTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalSharedTasksTable> {
  $$LocalSharedTasksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get spaceId =>
      $composableBuilder(column: $table.spaceId, builder: (column) => column);

  GeneratedColumn<DateTime> get dueAt =>
      $composableBuilder(column: $table.dueAt, builder: (column) => column);

  GeneratedColumn<bool> get isImportant => $composableBuilder(
      column: $table.isImportant, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get sourceText => $composableBuilder(
      column: $table.sourceText, builder: (column) => column);

  GeneratedColumn<bool> get sourceVisible => $composableBuilder(
      column: $table.sourceVisible, builder: (column) => column);

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<String> get assigneeId => $composableBuilder(
      column: $table.assigneeId, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get postedBy =>
      $composableBuilder(column: $table.postedBy, builder: (column) => column);

  GeneratedColumn<String> get updatedBy =>
      $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$LocalSharedTasksTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LocalSharedTasksTable,
    LocalSharedTask,
    $$LocalSharedTasksTableFilterComposer,
    $$LocalSharedTasksTableOrderingComposer,
    $$LocalSharedTasksTableAnnotationComposer,
    $$LocalSharedTasksTableCreateCompanionBuilder,
    $$LocalSharedTasksTableUpdateCompanionBuilder,
    (
      LocalSharedTask,
      BaseReferences<_$AppDatabase, $LocalSharedTasksTable, LocalSharedTask>
    ),
    LocalSharedTask,
    PrefetchHooks Function()> {
  $$LocalSharedTasksTableTableManager(
      _$AppDatabase db, $LocalSharedTasksTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalSharedTasksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalSharedTasksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalSharedTasksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> spaceId = const Value.absent(),
            Value<DateTime> dueAt = const Value.absent(),
            Value<bool> isImportant = const Value.absent(),
            Value<String?> note = const Value.absent(),
            Value<String?> sourceText = const Value.absent(),
            Value<bool> sourceVisible = const Value.absent(),
            Value<String> createdBy = const Value.absent(),
            Value<String?> assigneeId = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> postedBy = const Value.absent(),
            Value<String?> updatedBy = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalSharedTasksCompanion(
            id: id,
            title: title,
            spaceId: spaceId,
            dueAt: dueAt,
            isImportant: isImportant,
            note: note,
            sourceText: sourceText,
            sourceVisible: sourceVisible,
            createdBy: createdBy,
            assigneeId: assigneeId,
            status: status,
            postedBy: postedBy,
            updatedBy: updatedBy,
            deletedAt: deletedAt,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String title,
            required String spaceId,
            required DateTime dueAt,
            Value<bool> isImportant = const Value.absent(),
            Value<String?> note = const Value.absent(),
            Value<String?> sourceText = const Value.absent(),
            Value<bool> sourceVisible = const Value.absent(),
            required String createdBy,
            Value<String?> assigneeId = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> postedBy = const Value.absent(),
            Value<String?> updatedBy = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            required DateTime createdAt,
            required DateTime updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalSharedTasksCompanion.insert(
            id: id,
            title: title,
            spaceId: spaceId,
            dueAt: dueAt,
            isImportant: isImportant,
            note: note,
            sourceText: sourceText,
            sourceVisible: sourceVisible,
            createdBy: createdBy,
            assigneeId: assigneeId,
            status: status,
            postedBy: postedBy,
            updatedBy: updatedBy,
            deletedAt: deletedAt,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LocalSharedTasksTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $LocalSharedTasksTable,
    LocalSharedTask,
    $$LocalSharedTasksTableFilterComposer,
    $$LocalSharedTasksTableOrderingComposer,
    $$LocalSharedTasksTableAnnotationComposer,
    $$LocalSharedTasksTableCreateCompanionBuilder,
    $$LocalSharedTasksTableUpdateCompanionBuilder,
    (
      LocalSharedTask,
      BaseReferences<_$AppDatabase, $LocalSharedTasksTable, LocalSharedTask>
    ),
    LocalSharedTask,
    PrefetchHooks Function()>;
typedef $$LocalSharedTaskReceiptsTableCreateCompanionBuilder
    = LocalSharedTaskReceiptsCompanion Function({
  required String id,
  required String sharedTaskId,
  required String userId,
  Value<String> status,
  Value<String?> personalTaskId,
  Value<DateTime?> pulledAt,
  Value<DateTime?> ignoredAt,
  Value<int> rowid,
});
typedef $$LocalSharedTaskReceiptsTableUpdateCompanionBuilder
    = LocalSharedTaskReceiptsCompanion Function({
  Value<String> id,
  Value<String> sharedTaskId,
  Value<String> userId,
  Value<String> status,
  Value<String?> personalTaskId,
  Value<DateTime?> pulledAt,
  Value<DateTime?> ignoredAt,
  Value<int> rowid,
});

class $$LocalSharedTaskReceiptsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalSharedTaskReceiptsTable> {
  $$LocalSharedTaskReceiptsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sharedTaskId => $composableBuilder(
      column: $table.sharedTaskId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get personalTaskId => $composableBuilder(
      column: $table.personalTaskId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get pulledAt => $composableBuilder(
      column: $table.pulledAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get ignoredAt => $composableBuilder(
      column: $table.ignoredAt, builder: (column) => ColumnFilters(column));
}

class $$LocalSharedTaskReceiptsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalSharedTaskReceiptsTable> {
  $$LocalSharedTaskReceiptsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sharedTaskId => $composableBuilder(
      column: $table.sharedTaskId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get personalTaskId => $composableBuilder(
      column: $table.personalTaskId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get pulledAt => $composableBuilder(
      column: $table.pulledAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get ignoredAt => $composableBuilder(
      column: $table.ignoredAt, builder: (column) => ColumnOrderings(column));
}

class $$LocalSharedTaskReceiptsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalSharedTaskReceiptsTable> {
  $$LocalSharedTaskReceiptsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sharedTaskId => $composableBuilder(
      column: $table.sharedTaskId, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get personalTaskId => $composableBuilder(
      column: $table.personalTaskId, builder: (column) => column);

  GeneratedColumn<DateTime> get pulledAt =>
      $composableBuilder(column: $table.pulledAt, builder: (column) => column);

  GeneratedColumn<DateTime> get ignoredAt =>
      $composableBuilder(column: $table.ignoredAt, builder: (column) => column);
}

class $$LocalSharedTaskReceiptsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LocalSharedTaskReceiptsTable,
    LocalSharedTaskReceipt,
    $$LocalSharedTaskReceiptsTableFilterComposer,
    $$LocalSharedTaskReceiptsTableOrderingComposer,
    $$LocalSharedTaskReceiptsTableAnnotationComposer,
    $$LocalSharedTaskReceiptsTableCreateCompanionBuilder,
    $$LocalSharedTaskReceiptsTableUpdateCompanionBuilder,
    (
      LocalSharedTaskReceipt,
      BaseReferences<_$AppDatabase, $LocalSharedTaskReceiptsTable,
          LocalSharedTaskReceipt>
    ),
    LocalSharedTaskReceipt,
    PrefetchHooks Function()> {
  $$LocalSharedTaskReceiptsTableTableManager(
      _$AppDatabase db, $LocalSharedTaskReceiptsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalSharedTaskReceiptsTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalSharedTaskReceiptsTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalSharedTaskReceiptsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> sharedTaskId = const Value.absent(),
            Value<String> userId = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> personalTaskId = const Value.absent(),
            Value<DateTime?> pulledAt = const Value.absent(),
            Value<DateTime?> ignoredAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalSharedTaskReceiptsCompanion(
            id: id,
            sharedTaskId: sharedTaskId,
            userId: userId,
            status: status,
            personalTaskId: personalTaskId,
            pulledAt: pulledAt,
            ignoredAt: ignoredAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String sharedTaskId,
            required String userId,
            Value<String> status = const Value.absent(),
            Value<String?> personalTaskId = const Value.absent(),
            Value<DateTime?> pulledAt = const Value.absent(),
            Value<DateTime?> ignoredAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalSharedTaskReceiptsCompanion.insert(
            id: id,
            sharedTaskId: sharedTaskId,
            userId: userId,
            status: status,
            personalTaskId: personalTaskId,
            pulledAt: pulledAt,
            ignoredAt: ignoredAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LocalSharedTaskReceiptsTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $LocalSharedTaskReceiptsTable,
        LocalSharedTaskReceipt,
        $$LocalSharedTaskReceiptsTableFilterComposer,
        $$LocalSharedTaskReceiptsTableOrderingComposer,
        $$LocalSharedTaskReceiptsTableAnnotationComposer,
        $$LocalSharedTaskReceiptsTableCreateCompanionBuilder,
        $$LocalSharedTaskReceiptsTableUpdateCompanionBuilder,
        (
          LocalSharedTaskReceipt,
          BaseReferences<_$AppDatabase, $LocalSharedTaskReceiptsTable,
              LocalSharedTaskReceipt>
        ),
        LocalSharedTaskReceipt,
        PrefetchHooks Function()>;
typedef $$LocalSharedTaskUpdateEventsTableCreateCompanionBuilder
    = LocalSharedTaskUpdateEventsCompanion Function({
  required String id,
  required String sharedTaskId,
  required String updatedBy,
  required String changedFieldsJson,
  Value<String?> oldSnapshotJson,
  Value<String?> newSnapshotJson,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$LocalSharedTaskUpdateEventsTableUpdateCompanionBuilder
    = LocalSharedTaskUpdateEventsCompanion Function({
  Value<String> id,
  Value<String> sharedTaskId,
  Value<String> updatedBy,
  Value<String> changedFieldsJson,
  Value<String?> oldSnapshotJson,
  Value<String?> newSnapshotJson,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$LocalSharedTaskUpdateEventsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalSharedTaskUpdateEventsTable> {
  $$LocalSharedTaskUpdateEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sharedTaskId => $composableBuilder(
      column: $table.sharedTaskId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get updatedBy => $composableBuilder(
      column: $table.updatedBy, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get changedFieldsJson => $composableBuilder(
      column: $table.changedFieldsJson,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get oldSnapshotJson => $composableBuilder(
      column: $table.oldSnapshotJson,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get newSnapshotJson => $composableBuilder(
      column: $table.newSnapshotJson,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$LocalSharedTaskUpdateEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalSharedTaskUpdateEventsTable> {
  $$LocalSharedTaskUpdateEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sharedTaskId => $composableBuilder(
      column: $table.sharedTaskId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get updatedBy => $composableBuilder(
      column: $table.updatedBy, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get changedFieldsJson => $composableBuilder(
      column: $table.changedFieldsJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get oldSnapshotJson => $composableBuilder(
      column: $table.oldSnapshotJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get newSnapshotJson => $composableBuilder(
      column: $table.newSnapshotJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$LocalSharedTaskUpdateEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalSharedTaskUpdateEventsTable> {
  $$LocalSharedTaskUpdateEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sharedTaskId => $composableBuilder(
      column: $table.sharedTaskId, builder: (column) => column);

  GeneratedColumn<String> get updatedBy =>
      $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  GeneratedColumn<String> get changedFieldsJson => $composableBuilder(
      column: $table.changedFieldsJson, builder: (column) => column);

  GeneratedColumn<String> get oldSnapshotJson => $composableBuilder(
      column: $table.oldSnapshotJson, builder: (column) => column);

  GeneratedColumn<String> get newSnapshotJson => $composableBuilder(
      column: $table.newSnapshotJson, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$LocalSharedTaskUpdateEventsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LocalSharedTaskUpdateEventsTable,
    LocalSharedTaskUpdateEvent,
    $$LocalSharedTaskUpdateEventsTableFilterComposer,
    $$LocalSharedTaskUpdateEventsTableOrderingComposer,
    $$LocalSharedTaskUpdateEventsTableAnnotationComposer,
    $$LocalSharedTaskUpdateEventsTableCreateCompanionBuilder,
    $$LocalSharedTaskUpdateEventsTableUpdateCompanionBuilder,
    (
      LocalSharedTaskUpdateEvent,
      BaseReferences<_$AppDatabase, $LocalSharedTaskUpdateEventsTable,
          LocalSharedTaskUpdateEvent>
    ),
    LocalSharedTaskUpdateEvent,
    PrefetchHooks Function()> {
  $$LocalSharedTaskUpdateEventsTableTableManager(
      _$AppDatabase db, $LocalSharedTaskUpdateEventsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalSharedTaskUpdateEventsTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalSharedTaskUpdateEventsTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalSharedTaskUpdateEventsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> sharedTaskId = const Value.absent(),
            Value<String> updatedBy = const Value.absent(),
            Value<String> changedFieldsJson = const Value.absent(),
            Value<String?> oldSnapshotJson = const Value.absent(),
            Value<String?> newSnapshotJson = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalSharedTaskUpdateEventsCompanion(
            id: id,
            sharedTaskId: sharedTaskId,
            updatedBy: updatedBy,
            changedFieldsJson: changedFieldsJson,
            oldSnapshotJson: oldSnapshotJson,
            newSnapshotJson: newSnapshotJson,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String sharedTaskId,
            required String updatedBy,
            required String changedFieldsJson,
            Value<String?> oldSnapshotJson = const Value.absent(),
            Value<String?> newSnapshotJson = const Value.absent(),
            required DateTime createdAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalSharedTaskUpdateEventsCompanion.insert(
            id: id,
            sharedTaskId: sharedTaskId,
            updatedBy: updatedBy,
            changedFieldsJson: changedFieldsJson,
            oldSnapshotJson: oldSnapshotJson,
            newSnapshotJson: newSnapshotJson,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LocalSharedTaskUpdateEventsTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $LocalSharedTaskUpdateEventsTable,
        LocalSharedTaskUpdateEvent,
        $$LocalSharedTaskUpdateEventsTableFilterComposer,
        $$LocalSharedTaskUpdateEventsTableOrderingComposer,
        $$LocalSharedTaskUpdateEventsTableAnnotationComposer,
        $$LocalSharedTaskUpdateEventsTableCreateCompanionBuilder,
        $$LocalSharedTaskUpdateEventsTableUpdateCompanionBuilder,
        (
          LocalSharedTaskUpdateEvent,
          BaseReferences<_$AppDatabase, $LocalSharedTaskUpdateEventsTable,
              LocalSharedTaskUpdateEvent>
        ),
        LocalSharedTaskUpdateEvent,
        PrefetchHooks Function()>;
typedef $$LocalSpaceTaskTemplatesTableCreateCompanionBuilder
    = LocalSpaceTaskTemplatesCompanion Function({
  required String id,
  required String spaceId,
  required String createdBy,
  required String name,
  required String title,
  Value<String> note,
  Value<bool> isImportant,
  Value<int> daysFromNow,
  required int hour,
  required int minute,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$LocalSpaceTaskTemplatesTableUpdateCompanionBuilder
    = LocalSpaceTaskTemplatesCompanion Function({
  Value<String> id,
  Value<String> spaceId,
  Value<String> createdBy,
  Value<String> name,
  Value<String> title,
  Value<String> note,
  Value<bool> isImportant,
  Value<int> daysFromNow,
  Value<int> hour,
  Value<int> minute,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

class $$LocalSpaceTaskTemplatesTableFilterComposer
    extends Composer<_$AppDatabase, $LocalSpaceTaskTemplatesTable> {
  $$LocalSpaceTaskTemplatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get spaceId => $composableBuilder(
      column: $table.spaceId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get createdBy => $composableBuilder(
      column: $table.createdBy, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isImportant => $composableBuilder(
      column: $table.isImportant, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get daysFromNow => $composableBuilder(
      column: $table.daysFromNow, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get hour => $composableBuilder(
      column: $table.hour, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get minute => $composableBuilder(
      column: $table.minute, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));
}

class $$LocalSpaceTaskTemplatesTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalSpaceTaskTemplatesTable> {
  $$LocalSpaceTaskTemplatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get spaceId => $composableBuilder(
      column: $table.spaceId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get createdBy => $composableBuilder(
      column: $table.createdBy, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isImportant => $composableBuilder(
      column: $table.isImportant, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get daysFromNow => $composableBuilder(
      column: $table.daysFromNow, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get hour => $composableBuilder(
      column: $table.hour, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get minute => $composableBuilder(
      column: $table.minute, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));
}

class $$LocalSpaceTaskTemplatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalSpaceTaskTemplatesTable> {
  $$LocalSpaceTaskTemplatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get spaceId =>
      $composableBuilder(column: $table.spaceId, builder: (column) => column);

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<bool> get isImportant => $composableBuilder(
      column: $table.isImportant, builder: (column) => column);

  GeneratedColumn<int> get daysFromNow => $composableBuilder(
      column: $table.daysFromNow, builder: (column) => column);

  GeneratedColumn<int> get hour =>
      $composableBuilder(column: $table.hour, builder: (column) => column);

  GeneratedColumn<int> get minute =>
      $composableBuilder(column: $table.minute, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$LocalSpaceTaskTemplatesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LocalSpaceTaskTemplatesTable,
    LocalSpaceTaskTemplate,
    $$LocalSpaceTaskTemplatesTableFilterComposer,
    $$LocalSpaceTaskTemplatesTableOrderingComposer,
    $$LocalSpaceTaskTemplatesTableAnnotationComposer,
    $$LocalSpaceTaskTemplatesTableCreateCompanionBuilder,
    $$LocalSpaceTaskTemplatesTableUpdateCompanionBuilder,
    (
      LocalSpaceTaskTemplate,
      BaseReferences<_$AppDatabase, $LocalSpaceTaskTemplatesTable,
          LocalSpaceTaskTemplate>
    ),
    LocalSpaceTaskTemplate,
    PrefetchHooks Function()> {
  $$LocalSpaceTaskTemplatesTableTableManager(
      _$AppDatabase db, $LocalSpaceTaskTemplatesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalSpaceTaskTemplatesTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalSpaceTaskTemplatesTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalSpaceTaskTemplatesTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> spaceId = const Value.absent(),
            Value<String> createdBy = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> note = const Value.absent(),
            Value<bool> isImportant = const Value.absent(),
            Value<int> daysFromNow = const Value.absent(),
            Value<int> hour = const Value.absent(),
            Value<int> minute = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalSpaceTaskTemplatesCompanion(
            id: id,
            spaceId: spaceId,
            createdBy: createdBy,
            name: name,
            title: title,
            note: note,
            isImportant: isImportant,
            daysFromNow: daysFromNow,
            hour: hour,
            minute: minute,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String spaceId,
            required String createdBy,
            required String name,
            required String title,
            Value<String> note = const Value.absent(),
            Value<bool> isImportant = const Value.absent(),
            Value<int> daysFromNow = const Value.absent(),
            required int hour,
            required int minute,
            required DateTime createdAt,
            required DateTime updatedAt,
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalSpaceTaskTemplatesCompanion.insert(
            id: id,
            spaceId: spaceId,
            createdBy: createdBy,
            name: name,
            title: title,
            note: note,
            isImportant: isImportant,
            daysFromNow: daysFromNow,
            hour: hour,
            minute: minute,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LocalSpaceTaskTemplatesTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $LocalSpaceTaskTemplatesTable,
        LocalSpaceTaskTemplate,
        $$LocalSpaceTaskTemplatesTableFilterComposer,
        $$LocalSpaceTaskTemplatesTableOrderingComposer,
        $$LocalSpaceTaskTemplatesTableAnnotationComposer,
        $$LocalSpaceTaskTemplatesTableCreateCompanionBuilder,
        $$LocalSpaceTaskTemplatesTableUpdateCompanionBuilder,
        (
          LocalSpaceTaskTemplate,
          BaseReferences<_$AppDatabase, $LocalSpaceTaskTemplatesTable,
              LocalSpaceTaskTemplate>
        ),
        LocalSpaceTaskTemplate,
        PrefetchHooks Function()>;
typedef $$SyncOperationsTableCreateCompanionBuilder = SyncOperationsCompanion
    Function({
  required String id,
  required String entityType,
  required String entityId,
  required String operation,
  required String payloadJson,
  Value<String> status,
  Value<int> retryCount,
  Value<String?> lastError,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$SyncOperationsTableUpdateCompanionBuilder = SyncOperationsCompanion
    Function({
  Value<String> id,
  Value<String> entityType,
  Value<String> entityId,
  Value<String> operation,
  Value<String> payloadJson,
  Value<String> status,
  Value<int> retryCount,
  Value<String?> lastError,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$SyncOperationsTableFilterComposer
    extends Composer<_$AppDatabase, $SyncOperationsTable> {
  $$SyncOperationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entityId => $composableBuilder(
      column: $table.entityId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get operation => $composableBuilder(
      column: $table.operation, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get retryCount => $composableBuilder(
      column: $table.retryCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastError => $composableBuilder(
      column: $table.lastError, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$SyncOperationsTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncOperationsTable> {
  $$SyncOperationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entityId => $composableBuilder(
      column: $table.entityId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get operation => $composableBuilder(
      column: $table.operation, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get retryCount => $composableBuilder(
      column: $table.retryCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastError => $composableBuilder(
      column: $table.lastError, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$SyncOperationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncOperationsTable> {
  $$SyncOperationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => column);

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get operation =>
      $composableBuilder(column: $table.operation, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get retryCount => $composableBuilder(
      column: $table.retryCount, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$SyncOperationsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SyncOperationsTable,
    SyncOperation,
    $$SyncOperationsTableFilterComposer,
    $$SyncOperationsTableOrderingComposer,
    $$SyncOperationsTableAnnotationComposer,
    $$SyncOperationsTableCreateCompanionBuilder,
    $$SyncOperationsTableUpdateCompanionBuilder,
    (
      SyncOperation,
      BaseReferences<_$AppDatabase, $SyncOperationsTable, SyncOperation>
    ),
    SyncOperation,
    PrefetchHooks Function()> {
  $$SyncOperationsTableTableManager(
      _$AppDatabase db, $SyncOperationsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncOperationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncOperationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncOperationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> entityType = const Value.absent(),
            Value<String> entityId = const Value.absent(),
            Value<String> operation = const Value.absent(),
            Value<String> payloadJson = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<int> retryCount = const Value.absent(),
            Value<String?> lastError = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SyncOperationsCompanion(
            id: id,
            entityType: entityType,
            entityId: entityId,
            operation: operation,
            payloadJson: payloadJson,
            status: status,
            retryCount: retryCount,
            lastError: lastError,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String entityType,
            required String entityId,
            required String operation,
            required String payloadJson,
            Value<String> status = const Value.absent(),
            Value<int> retryCount = const Value.absent(),
            Value<String?> lastError = const Value.absent(),
            required DateTime createdAt,
            required DateTime updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              SyncOperationsCompanion.insert(
            id: id,
            entityType: entityType,
            entityId: entityId,
            operation: operation,
            payloadJson: payloadJson,
            status: status,
            retryCount: retryCount,
            lastError: lastError,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SyncOperationsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SyncOperationsTable,
    SyncOperation,
    $$SyncOperationsTableFilterComposer,
    $$SyncOperationsTableOrderingComposer,
    $$SyncOperationsTableAnnotationComposer,
    $$SyncOperationsTableCreateCompanionBuilder,
    $$SyncOperationsTableUpdateCompanionBuilder,
    (
      SyncOperation,
      BaseReferences<_$AppDatabase, $SyncOperationsTable, SyncOperation>
    ),
    SyncOperation,
    PrefetchHooks Function()>;
typedef $$AiParseCacheEntriesTableCreateCompanionBuilder
    = AiParseCacheEntriesCompanion Function({
  required String inputHash,
  required String sourceText,
  required String resultJson,
  required String model,
  required int parserVersion,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$AiParseCacheEntriesTableUpdateCompanionBuilder
    = AiParseCacheEntriesCompanion Function({
  Value<String> inputHash,
  Value<String> sourceText,
  Value<String> resultJson,
  Value<String> model,
  Value<int> parserVersion,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$AiParseCacheEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $AiParseCacheEntriesTable> {
  $$AiParseCacheEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get inputHash => $composableBuilder(
      column: $table.inputHash, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sourceText => $composableBuilder(
      column: $table.sourceText, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get resultJson => $composableBuilder(
      column: $table.resultJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get model => $composableBuilder(
      column: $table.model, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get parserVersion => $composableBuilder(
      column: $table.parserVersion, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$AiParseCacheEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $AiParseCacheEntriesTable> {
  $$AiParseCacheEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get inputHash => $composableBuilder(
      column: $table.inputHash, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sourceText => $composableBuilder(
      column: $table.sourceText, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get resultJson => $composableBuilder(
      column: $table.resultJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get model => $composableBuilder(
      column: $table.model, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get parserVersion => $composableBuilder(
      column: $table.parserVersion,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$AiParseCacheEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AiParseCacheEntriesTable> {
  $$AiParseCacheEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get inputHash =>
      $composableBuilder(column: $table.inputHash, builder: (column) => column);

  GeneratedColumn<String> get sourceText => $composableBuilder(
      column: $table.sourceText, builder: (column) => column);

  GeneratedColumn<String> get resultJson => $composableBuilder(
      column: $table.resultJson, builder: (column) => column);

  GeneratedColumn<String> get model =>
      $composableBuilder(column: $table.model, builder: (column) => column);

  GeneratedColumn<int> get parserVersion => $composableBuilder(
      column: $table.parserVersion, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$AiParseCacheEntriesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AiParseCacheEntriesTable,
    AiParseCacheEntry,
    $$AiParseCacheEntriesTableFilterComposer,
    $$AiParseCacheEntriesTableOrderingComposer,
    $$AiParseCacheEntriesTableAnnotationComposer,
    $$AiParseCacheEntriesTableCreateCompanionBuilder,
    $$AiParseCacheEntriesTableUpdateCompanionBuilder,
    (
      AiParseCacheEntry,
      BaseReferences<_$AppDatabase, $AiParseCacheEntriesTable,
          AiParseCacheEntry>
    ),
    AiParseCacheEntry,
    PrefetchHooks Function()> {
  $$AiParseCacheEntriesTableTableManager(
      _$AppDatabase db, $AiParseCacheEntriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AiParseCacheEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AiParseCacheEntriesTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AiParseCacheEntriesTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> inputHash = const Value.absent(),
            Value<String> sourceText = const Value.absent(),
            Value<String> resultJson = const Value.absent(),
            Value<String> model = const Value.absent(),
            Value<int> parserVersion = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AiParseCacheEntriesCompanion(
            inputHash: inputHash,
            sourceText: sourceText,
            resultJson: resultJson,
            model: model,
            parserVersion: parserVersion,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String inputHash,
            required String sourceText,
            required String resultJson,
            required String model,
            required int parserVersion,
            required DateTime createdAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              AiParseCacheEntriesCompanion.insert(
            inputHash: inputHash,
            sourceText: sourceText,
            resultJson: resultJson,
            model: model,
            parserVersion: parserVersion,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$AiParseCacheEntriesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $AiParseCacheEntriesTable,
    AiParseCacheEntry,
    $$AiParseCacheEntriesTableFilterComposer,
    $$AiParseCacheEntriesTableOrderingComposer,
    $$AiParseCacheEntriesTableAnnotationComposer,
    $$AiParseCacheEntriesTableCreateCompanionBuilder,
    $$AiParseCacheEntriesTableUpdateCompanionBuilder,
    (
      AiParseCacheEntry,
      BaseReferences<_$AppDatabase, $AiParseCacheEntriesTable,
          AiParseCacheEntry>
    ),
    AiParseCacheEntry,
    PrefetchHooks Function()>;
typedef $$OcrTextCacheEntriesTableCreateCompanionBuilder
    = OcrTextCacheEntriesCompanion Function({
  required String imageHash,
  required String recognizedText,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$OcrTextCacheEntriesTableUpdateCompanionBuilder
    = OcrTextCacheEntriesCompanion Function({
  Value<String> imageHash,
  Value<String> recognizedText,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$OcrTextCacheEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $OcrTextCacheEntriesTable> {
  $$OcrTextCacheEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get imageHash => $composableBuilder(
      column: $table.imageHash, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get recognizedText => $composableBuilder(
      column: $table.recognizedText,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$OcrTextCacheEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $OcrTextCacheEntriesTable> {
  $$OcrTextCacheEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get imageHash => $composableBuilder(
      column: $table.imageHash, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get recognizedText => $composableBuilder(
      column: $table.recognizedText,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$OcrTextCacheEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $OcrTextCacheEntriesTable> {
  $$OcrTextCacheEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get imageHash =>
      $composableBuilder(column: $table.imageHash, builder: (column) => column);

  GeneratedColumn<String> get recognizedText => $composableBuilder(
      column: $table.recognizedText, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$OcrTextCacheEntriesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $OcrTextCacheEntriesTable,
    OcrTextCacheEntry,
    $$OcrTextCacheEntriesTableFilterComposer,
    $$OcrTextCacheEntriesTableOrderingComposer,
    $$OcrTextCacheEntriesTableAnnotationComposer,
    $$OcrTextCacheEntriesTableCreateCompanionBuilder,
    $$OcrTextCacheEntriesTableUpdateCompanionBuilder,
    (
      OcrTextCacheEntry,
      BaseReferences<_$AppDatabase, $OcrTextCacheEntriesTable,
          OcrTextCacheEntry>
    ),
    OcrTextCacheEntry,
    PrefetchHooks Function()> {
  $$OcrTextCacheEntriesTableTableManager(
      _$AppDatabase db, $OcrTextCacheEntriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OcrTextCacheEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OcrTextCacheEntriesTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OcrTextCacheEntriesTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> imageHash = const Value.absent(),
            Value<String> recognizedText = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              OcrTextCacheEntriesCompanion(
            imageHash: imageHash,
            recognizedText: recognizedText,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String imageHash,
            required String recognizedText,
            required DateTime createdAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              OcrTextCacheEntriesCompanion.insert(
            imageHash: imageHash,
            recognizedText: recognizedText,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$OcrTextCacheEntriesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $OcrTextCacheEntriesTable,
    OcrTextCacheEntry,
    $$OcrTextCacheEntriesTableFilterComposer,
    $$OcrTextCacheEntriesTableOrderingComposer,
    $$OcrTextCacheEntriesTableAnnotationComposer,
    $$OcrTextCacheEntriesTableCreateCompanionBuilder,
    $$OcrTextCacheEntriesTableUpdateCompanionBuilder,
    (
      OcrTextCacheEntry,
      BaseReferences<_$AppDatabase, $OcrTextCacheEntriesTable,
          OcrTextCacheEntry>
    ),
    OcrTextCacheEntry,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$LocalTasksTableTableManager get localTasks =>
      $$LocalTasksTableTableManager(_db, _db.localTasks);
  $$LocalCoursesTableTableManager get localCourses =>
      $$LocalCoursesTableTableManager(_db, _db.localCourses);
  $$LocalSourcesTableTableManager get localSources =>
      $$LocalSourcesTableTableManager(_db, _db.localSources);
  $$LocalRemindersTableTableManager get localReminders =>
      $$LocalRemindersTableTableManager(_db, _db.localReminders);
  $$LocalSpacesTableTableManager get localSpaces =>
      $$LocalSpacesTableTableManager(_db, _db.localSpaces);
  $$LocalSpaceMembersTableTableManager get localSpaceMembers =>
      $$LocalSpaceMembersTableTableManager(_db, _db.localSpaceMembers);
  $$LocalSharedTasksTableTableManager get localSharedTasks =>
      $$LocalSharedTasksTableTableManager(_db, _db.localSharedTasks);
  $$LocalSharedTaskReceiptsTableTableManager get localSharedTaskReceipts =>
      $$LocalSharedTaskReceiptsTableTableManager(
          _db, _db.localSharedTaskReceipts);
  $$LocalSharedTaskUpdateEventsTableTableManager
      get localSharedTaskUpdateEvents =>
          $$LocalSharedTaskUpdateEventsTableTableManager(
              _db, _db.localSharedTaskUpdateEvents);
  $$LocalSpaceTaskTemplatesTableTableManager get localSpaceTaskTemplates =>
      $$LocalSpaceTaskTemplatesTableTableManager(
          _db, _db.localSpaceTaskTemplates);
  $$SyncOperationsTableTableManager get syncOperations =>
      $$SyncOperationsTableTableManager(_db, _db.syncOperations);
  $$AiParseCacheEntriesTableTableManager get aiParseCacheEntries =>
      $$AiParseCacheEntriesTableTableManager(_db, _db.aiParseCacheEntries);
  $$OcrTextCacheEntriesTableTableManager get ocrTextCacheEntries =>
      $$OcrTextCacheEntriesTableTableManager(_db, _db.ocrTextCacheEntries);
}
