import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/dev/preview_seed.dart';
import 'package:drift/native.dart';

/// 前端预览模式：跳过登录与云同步，使用内存数据库和假数据。
///
/// 仅用于界面调试与截图，启动方式：
/// `flutter run --dart-define=ALLFLOW_PREVIEW=true`
const bool kPreviewMode = bool.fromEnvironment('ALLFLOW_PREVIEW');

Future<AppDatabase> openPreviewDatabase() async {
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  await seedPreviewData(db, DateTime.now());
  return db;
}
