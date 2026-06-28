import 'package:allflow/models/course.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:drift/drift.dart';

Course localCourseToModel(LocalCourse row) {
  return Course(
    id: row.id,
    userId: row.userId,
    name: row.name,
    colorHex: row.colorHex,
    activeTaskCount: row.activeTaskCount,
    deletedAt: row.deletedAt,
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
  );
}

LocalCoursesCompanion courseToCompanion(Course c) {
  return LocalCoursesCompanion(
    id: Value(c.id),
    userId: Value(c.userId),
    name: Value(c.name),
    colorHex: Value(c.colorHex),
    activeTaskCount: Value(c.activeTaskCount),
    deletedAt: Value(c.deletedAt),
    createdAt: Value(c.createdAt),
    updatedAt: Value(c.updatedAt),
  );
}

Map<String, dynamic> courseToJson(Course c) {
  return {
    'id': c.id,
    'user_id': c.userId,
    'name': c.name,
    'color': c.colorHex,
    'deleted_at': c.deletedAt?.toUtc().toIso8601String(),
    'created_at': c.createdAt.toUtc().toIso8601String(),
    'updated_at': c.updatedAt.toUtc().toIso8601String(),
  };
}
