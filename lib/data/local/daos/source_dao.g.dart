// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'source_dao.dart';

// ignore_for_file: type=lint
mixin _$SourceDaoMixin on DatabaseAccessor<AppDatabase> {
  $LocalSourcesTable get localSources => attachedDatabase.localSources;
  SourceDaoManager get managers => SourceDaoManager(this);
}

class SourceDaoManager {
  final _$SourceDaoMixin _db;
  SourceDaoManager(this._db);
  $$LocalSourcesTableTableManager get localSources =>
      $$LocalSourcesTableTableManager(_db.attachedDatabase, _db.localSources);
}
