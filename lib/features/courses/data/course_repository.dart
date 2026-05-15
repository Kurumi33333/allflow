import 'package:uuid/uuid.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/models/course.dart';
import 'package:allflow/core/mappers/course_mapper.dart';

class CourseRepository {
  CourseRepository(this._db);
  final AppDatabase _db;
  static const _uuid = Uuid();

  Future<List<Course>> getAll() async {
    final rows = await _db.courseDao.getAll();
    return rows.map(localCourseToModel).toList();
  }

  Stream<List<Course>> watchAll() {
    return _db.courseDao.watchAll().map(
          (rows) => rows.map(localCourseToModel).toList(),
        );
  }

  Future<Course?> getById(String id) async {
    final row = await _db.courseDao.getById(id);
    return row == null ? null : localCourseToModel(row);
  }

  Future<Course> create(Course course) async {
    final now = DateTime.now();
    final c = Course(
      id: course.id.isEmpty ? _uuid.v4() : course.id,
      userId: course.userId,
      name: course.name,
      colorHex: course.colorHex,
      createdAt: now,
      updatedAt: now,
    );
    await _db.courseDao.insert(courseToCompanion(c));
    return c;
  }

  Future<void> update(Course course) async {
    await _db.courseDao.updateRow(courseToCompanion(course));
  }

  Future<void> softDelete(String id) async {
    await _db.courseDao.softDelete(id);
  }
}
