import 'package:allflow/data/local/app_database.dart';
import 'package:drift/native.dart';

/// Keep the Android/iOS preview database path unchanged.
Future<AppDatabase> createPreviewDatabase() async {
  return AppDatabase.forTesting(NativeDatabase.memory());
}
