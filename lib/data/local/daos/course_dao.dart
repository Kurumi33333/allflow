import 'package:drift/drift.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/data/local/tables/local_courses.dart';

part 'course_dao.g.dart';

@DriftAccessor(tables: [LocalCourses])
class CourseDao extends DatabaseAccessor<AppDatabase> with _$CourseDaoMixin {
  CourseDao(super.db);

  Future<List<LocalCourse>> getAll() =>
      (select(localCourses)..where((t) => t.deletedAt.isNull())).get();

  Stream<List<LocalCourse>> watchAll() =>
      (select(localCourses)..where((t) => t.deletedAt.isNull())).watch();

  Future<LocalCourse?> getById(String id) =>
      (select(localCourses)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<LocalCourse?> getByName(String name, {String? userId}) {
    final query = select(localCourses)
      ..where((t) => t.deletedAt.isNull())
      ..where((t) => t.name.equals(name));
    if (userId != null) {
      query.where((t) => t.userId.equals(userId));
    }
    query.limit(1);
    return query.getSingleOrNull();
  }

  Future<List<LocalCourse>> getByIds(Iterable<String> ids) {
    final values = ids.toList(growable: false);
    if (values.isEmpty) return Future.value(const []);
    return (select(localCourses)..where((t) => t.id.isIn(values))).get();
  }

  Future<int> insert(LocalCoursesCompanion entry) =>
      into(localCourses).insert(entry);

  Future<void> upsertAll(List<LocalCoursesCompanion> entries) {
    if (entries.isEmpty) return Future.value();
    return batch((batch) {
      batch.insertAllOnConflictUpdate(localCourses, entries);
    });
  }

  Future<bool> updateRow(LocalCoursesCompanion entry) =>
      update(localCourses).replace(entry);

  Future<int> softDelete(String id) =>
      (update(localCourses)..where((t) => t.id.equals(id)))
          .write(LocalCoursesCompanion(deletedAt: Value(DateTime.now())));
}
