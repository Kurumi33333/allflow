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

  Future<int> insert(LocalCoursesCompanion entry) =>
      into(localCourses).insert(entry);

  Future<bool> updateRow(LocalCoursesCompanion entry) =>
      update(localCourses).replace(entry);

  Future<int> softDelete(String id) =>
      (update(localCourses)..where((t) => t.id.equals(id)))
          .write(LocalCoursesCompanion(deletedAt: Value(DateTime.now())));
}
