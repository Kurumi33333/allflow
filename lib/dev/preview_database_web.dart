import 'package:allflow/data/local/app_database.dart';
import 'package:drift/wasm.dart';
import 'package:sqlite3/wasm.dart';

/// Web-only replacement for NativeDatabase.memory().
/// The same Drift schema and seed code are used by the real app's widgets.
Future<AppDatabase> createPreviewDatabase() async {
  final sqlite = await WasmSqlite3.loadFromUrl(Uri.parse('sqlite3.wasm'));
  // The WASM build of sqlite3 ships without a file system; opening any database
  // before one is registered fails with "no such vfs". The preview keeps its
  // seed data in memory, so an in-memory VFS as the default is all it needs.
  sqlite.registerVirtualFileSystem(InMemoryFileSystem(), makeDefault: true);
  return AppDatabase.forTesting(WasmDatabase.inMemory(sqlite));
}
