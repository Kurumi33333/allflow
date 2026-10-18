import 'package:drift/drift.dart';

/// Web never opens the production device database.
/// Its ProviderScope uses a preview-only WASM executor instead.
QueryExecutor openAppDatabaseConnection() {
  throw UnsupportedError('Production local database unavailable on Web. Use ALLFLOW_PREVIEW=true.');
}
