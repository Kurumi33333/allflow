import 'package:drift/drift.dart';

@TableIndex.sql(
  'CREATE INDEX local_space_members_space_status_idx '
  'ON local_space_members (space_id, status);',
)
@TableIndex.sql(
  'CREATE INDEX local_space_members_user_status_idx '
  'ON local_space_members (user_id, status);',
)
class LocalSpaceMembers extends Table {
  TextColumn get id => text()();
  TextColumn get spaceId => text()();
  TextColumn get userId => text()();
  TextColumn get role => text()();
  TextColumn get status => text().withDefault(const Constant('active'))();
  TextColumn get displayName => text().nullable()();
  TextColumn get avatarUrl => text().nullable()();
  DateTimeColumn get joinedAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get pinnedAt => dateTime().nullable()();
  TextColumn get approvedBy => text().nullable()();
  DateTimeColumn get approvedAt => dateTime().nullable()();
  TextColumn get removedBy => text().nullable()();
  DateTimeColumn get removedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
        {spaceId, userId}
      ];

  @override
  String get tableName => 'local_space_members';
}
