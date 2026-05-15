// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'space_dao.dart';

// ignore_for_file: type=lint
mixin _$SpaceDaoMixin on DatabaseAccessor<AppDatabase> {
  $LocalSpacesTable get localSpaces => attachedDatabase.localSpaces;
  SpaceDaoManager get managers => SpaceDaoManager(this);
}

class SpaceDaoManager {
  final _$SpaceDaoMixin _db;
  SpaceDaoManager(this._db);
  $$LocalSpacesTableTableManager get localSpaces =>
      $$LocalSpacesTableTableManager(_db.attachedDatabase, _db.localSpaces);
}
