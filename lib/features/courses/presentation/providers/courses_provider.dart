import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:allflow/models/course.dart';
import 'package:allflow/data/mock_data.dart';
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
    // Phase 2: mock fallback. Phase 6: swap to repository.
    return List<Course>.from(mockCourses);
  }

  void addCourse(Course course) {
    final current = state.value ?? [];
    state = AsyncValue.data([course, ...current]);
  }

  void updateCourse(Course course) {
    final current = state.value ?? [];
    state = AsyncValue.data([
      for (final c in current) c.id == course.id ? course : c,
    ]);
  }

  void removeCourse(String id) {
    final current = state.value ?? [];
    state = AsyncValue.data(current.where((c) => c.id != id).toList());
  }
}
