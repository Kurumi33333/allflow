import 'dart:async';
import 'dart:convert';

import 'package:allflow/data/remote/supabase_task_client.dart';
import 'package:allflow/services/ai/ai_parsing_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('does not start inference for blank text without an image', () async {
    final remoteClient = _CountingSupabaseRemoteClient();
    final service = AiParsingService(remoteClient);

    await expectLater(service.parseDetailed(' \t\n '), throwsArgumentError);

    expect(remoteClient.aiParseCalls, 0);
  });

  test('gives up on a hung edge call after the timeout', () async {
    final remoteClient = _HangingSupabaseRemoteClient();
    final service = AiParsingService(
      remoteClient,
      timeout: const Duration(milliseconds: 20),
    );

    await expectLater(
      service.parseDetailed('周五交报告'),
      throwsA(isA<TimeoutException>()),
    );
  });

  test('formatAiParseFailureRawResponse preserves edge error body', () {
    final raw = formatAiParseFailureRawResponse(
      AiParseRemoteException(
        status: 502,
        data: {
          'error': 'Failed to parse AI response',
          'raw_content': '{"tasks":[',
        },
      ),
    );

    final decoded = jsonDecode(raw);
    expect(decoded['status'], 502);
    expect(decoded['response']['raw_content'], '{"tasks":[');
  });
}

class _CountingSupabaseRemoteClient extends SupabaseRemoteClient {
  _CountingSupabaseRemoteClient()
      : super(SupabaseClient('https://example.supabase.co', 'test-key'));

  int aiParseCalls = 0;

  @override
  Future<Map<String, dynamic>> callAiParse(String text,
      {String? imageBase64}) async {
    aiParseCalls += 1;
    return {};
  }
}

class _HangingSupabaseRemoteClient extends SupabaseRemoteClient {
  _HangingSupabaseRemoteClient()
      : super(SupabaseClient('https://example.supabase.co', 'test-key'));

  @override
  Future<Map<String, dynamic>> callAiParse(String text, {String? imageBase64}) {
    return Completer<Map<String, dynamic>>().future;
  }
}
