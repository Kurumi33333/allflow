import 'dart:convert';

import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/services/ai/ai_parse_cache_repository.dart';
import 'package:allflow/features/capture/presentation/services/ocr_text_cache_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('AI parse cache returns stored response for the same input key',
      () async {
    final repository = AiParseCacheRepository(db);
    final key = AiParseCacheRepository.cacheKey(
      sourceText: '明天交数学作业',
      currentDate: DateTime(2026, 6, 17),
      parserVersion: 1,
    );
    final response = {
      'tasks': [
        {'title': '交数学作业'}
      ],
      'invalid_tasks': [],
      'source_summary': '明天交数学作业',
    };

    await repository.put(
      inputHash: key,
      sourceText: '明天交数学作业',
      resultJson: jsonEncode(response),
      model: 'deepseek-v4-flash',
      parserVersion: 1,
    );

    final cached = await repository.get(key);

    expect(cached, isNotNull);
    expect(jsonDecode(cached!.resultJson)['tasks'][0]['title'], '交数学作业');
  });

  test('AI parse cache can be cleared without affecting other cache tables',
      () async {
    final aiRepository = AiParseCacheRepository(db);
    final ocrRepository = OcrTextCacheRepository(db);
    final aiKey = AiParseCacheRepository.cacheKey(
      sourceText: '明天交数学作业',
      currentDate: DateTime(2026, 6, 17),
      parserVersion: 1,
    );
    final ocrKey = OcrTextCacheRepository.cacheKey([1, 2, 3, 4]);

    await aiRepository.put(
      inputHash: aiKey,
      sourceText: '明天交数学作业',
      resultJson: jsonEncode({'tasks': []}),
      model: 'deepseek-v4-flash',
      parserVersion: 1,
    );
    await ocrRepository.put(imageHash: ocrKey, recognizedText: '周五交报告');

    expect(await aiRepository.clear(), 1);
    expect(await aiRepository.get(aiKey), isNull);
    expect((await ocrRepository.get(ocrKey))?.recognizedText, '周五交报告');
  });

  test('OCR text cache returns stored text for the same image hash', () async {
    final repository = OcrTextCacheRepository(db);
    final key = OcrTextCacheRepository.cacheKey([1, 2, 3, 4]);

    await repository.put(imageHash: key, recognizedText: '周五交报告');

    final cached = await repository.get(key);

    expect(cached?.recognizedText, '周五交报告');
  });

  test('performance cache tables and indexes are created', () async {
    final rows = await db
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type IN ('table', 'index')",
        )
        .get();
    final names = rows.map((row) => row.read<String>('name')).toSet();

    expect(names, contains('ai_parse_cache_entries'));
    expect(names, contains('ocr_text_cache_entries'));
    expect(names, contains('local_tasks_deleted_due_idx'));
    expect(names, contains('local_shared_tasks_space_deleted_due_idx'));
    expect(names, contains('local_space_members_space_status_idx'));
    expect(names, contains('sync_operations_status_created_idx'));
  });
}
