import 'package:allflow/data/local/app_database.dart';
import 'package:drift/wasm.dart';
import 'package:sqlite3/wasm.dart';

/// Web-only replacement for NativeDatabase.memory().
/// The same Drift schema and seed code are used by the real app's widgets.
Future<AppDatabase> createPreviewDatabase() async {
  final sqlite = await WasmSqlite3.loadFromUrl(Uri.parse('sqlite3.wasm'));
  return AppDatabase.forTesting(WasmDatabase.inMemory(sqlite));
}
