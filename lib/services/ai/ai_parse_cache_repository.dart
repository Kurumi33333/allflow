import 'dart:convert';

import 'package:allflow/core/constants/app_cache_tokens.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:crypto/crypto.dart';

class AiParseCacheRepository {
  const AiParseCacheRepository(this._db);

  final AppDatabase _db;

  static String cacheKey({
    required String sourceText,
    required DateTime currentDate,
    required int parserVersion,
  }) {
    final normalizedDate = DateTime(
      currentDate.year,
      currentDate.month,
      currentDate.day,
    ).toIso8601String();
    return sha256
        .convert(utf8.encode('$sourceText|$normalizedDate|$parserVersion'))
        .toString();
  }

  Future<AiParseCacheEntry?> get(String inputHash) {
    return (_db.select(_db.aiParseCacheEntries)
          ..where((entry) => entry.inputHash.equals(inputHash))
          ..limit(1))
        .getSingleOrNull();
  }

  Future<void> put({
    required String inputHash,
    required String sourceText,
    required String resultJson,
    required String model,
    required int parserVersion,
  }) async {
    await _db.into(_db.aiParseCacheEntries).insertOnConflictUpdate(
          AiParseCacheEntriesCompanion.insert(
            inputHash: inputHash,
            sourceText: sourceText,
            resultJson: resultJson,
            model: model,
            parserVersion: parserVersion,
            createdAt: DateTime.now(),
          ),
        );
    await _trim();
  }

  Future<int> clear() {
    return _db.delete(_db.aiParseCacheEntries).go();
  }

  Future<void> _trim() {
    return _db.customStatement(
      'DELETE FROM ai_parse_cache_entries '
      'WHERE input_hash NOT IN ('
      'SELECT input_hash FROM ai_parse_cache_entries '
      'ORDER BY created_at DESC '
      'LIMIT ${AppCacheTokens.aiParseMaxEntries}'
      ')',
    );
  }
}
