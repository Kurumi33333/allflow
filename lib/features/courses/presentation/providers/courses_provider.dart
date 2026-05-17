import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:allflow/models/course.dart';
import 'package:allflow/core/providers/database_provider.dart';
import 'package:allflow/features/courses/data/course_repository.dart';

final courseRepositoryProvider = Provider<CourseRepository>((ref) {
  return CourseRepository(ref.watch(appDatabaseProvider));
});

final coursesProvider =
    AsyncNotifierProvider<CoursesNotifier, List<Course>>(
  CoursesNotifier.new,
);

class CoursesNotifier extends AsyncNotifier<List<Course>> {
  @override
  Future<List<Course>> build() async {
    final repo = ref.watch(courseRepositoryProvider);
    return repo.getAll();
  }

  Future<void> addCourse(Course course) async {
    final repo = ref.read(courseRepositoryProvider);
    final created = await repo.create(course);
    final current = state.value ?? [];
    state = AsyncValue.data([created, ...current]);
  }

  Future<void> updateCourse(Course course) async {
    final repo = ref.read(courseRepositoryProvider);
    await repo.update(course);
    final current = state.value ?? [];
    state = AsyncValue.data([
      for (final c in current) c.id == course.id ? course : c,
    ]);
  }

  Future<void> removeCourse(String id) async {
    final repo = ref.read(courseRepositoryProvider);
    await repo.softDelete(id);
    final current = state.value ?? [];
    state = AsyncValue.data(current.where((c) => c.id != id).toList());
  }
}
