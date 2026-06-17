import 'package:allflow/core/constants/app_cache_tokens.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:crypto/crypto.dart';

class OcrTextCacheRepository {
  const OcrTextCacheRepository(this._db);

  final AppDatabase _db;

  static String cacheKey(List<int> imageBytes) {
    return sha256.convert(imageBytes).toString();
  }

  Future<OcrTextCacheEntry?> get(String imageHash) {
    return (_db.select(_db.ocrTextCacheEntries)
          ..where((entry) => entry.imageHash.equals(imageHash))
          ..limit(1))
        .getSingleOrNull();
  }

  Future<void> put({
    required String imageHash,
    required String recognizedText,
  }) async {
    await _db.into(_db.ocrTextCacheEntries).insertOnConflictUpdate(
          OcrTextCacheEntriesCompanion.insert(
            imageHash: imageHash,
            recognizedText: recognizedText,
            createdAt: DateTime.now(),
          ),
        );
    await _trim();
  }

  Future<void> _trim() {
    return _db.customStatement(
      'DELETE FROM ocr_text_cache_entries '
      'WHERE image_hash NOT IN ('
      'SELECT image_hash FROM ocr_text_cache_entries '
      'ORDER BY created_at DESC '
      'LIMIT ${AppCacheTokens.ocrTextMaxEntries}'
      ')',
    );
  }
}
