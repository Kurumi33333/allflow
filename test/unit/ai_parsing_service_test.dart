import 'dart:convert';

import 'package:allflow/data/remote/supabase_task_client.dart';
import 'package:allflow/services/ai/ai_parsing_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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
