import 'package:drift/drift.dart';

class LocalSpaceMembers extends Table {
  TextColumn get id => text()();
  TextColumn get spaceId => text()();
  TextColumn get userId => text()();
  TextColumn get role => text()();
  DateTimeColumn get joinedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
        {spaceId, userId}
      ];

  @override
  String get tableName => 'local_space_members';
}
