import 'package:uuid/uuid.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/core/mappers/space_mapper.dart';

class SpaceRepository {
  SpaceRepository(this._db);
  final AppDatabase _db;
  static const _uuid = Uuid();

  Future<List<Space>> getAll() async {
    final rows = await _db.spaceDao.getAll();
    return rows.map(localSpaceToModel).toList();
  }

  Stream<List<Space>> watchAll() {
    return _db.spaceDao.watchAll().map(
          (rows) => rows.map(localSpaceToModel).toList(),
        );
  }

  Future<Space?> getById(String id) async {
    final row = await _db.spaceDao.getById(id);
    return row == null ? null : localSpaceToModel(row);
  }

  Future<Space> create(Space space) async {
    final now = DateTime.now();
    final s = Space(
      id: space.id.isEmpty ? _uuid.v4() : space.id,
      name: space.name,
      type: space.type,
      ownerId: space.ownerId,
      inviteCode: space.inviteCode,
      createdAt: now,
      updatedAt: now,
    );
    await _db.spaceDao.insert(spaceToCompanion(s));
    return s;
  }

  Future<void> softDelete(String id) async {
    await _db.spaceDao.softDelete(id);
  }
}
