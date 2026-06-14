import 'dart:convert';

import 'package:allflow/data/remote/supabase_task_client.dart';
import 'package:allflow/services/ai/ai_draft_parser.dart';

class AiParseEnvelope {
  AiParseEnvelope({
    required this.result,
    required this.rawResponse,
  });

  final AiParseResult result;
  final Map<String, dynamic> rawResponse;
}

class AiParsingService {
  AiParsingService(this._remoteClient);
  final SupabaseRemoteClient _remoteClient;

  Future<AiParseResult> parse(String text, {String? imageBase64}) async {
    final envelope = await parseDetailed(text, imageBase64: imageBase64);
    return envelope.result;
  }

  Future<AiParseEnvelope> parseDetailed(String text,
      {String? imageBase64}) async {
    final json =
        await _remoteClient.callAiParse(text, imageBase64: imageBase64);
    return AiParseEnvelope(
      result: AiDraftParser.parseResponse(json),
      rawResponse: json,
    );
  }
}

String formatAiParseFailureRawResponse(Object error) {
  if (error is AiParseRemoteException) {
    return jsonEncode({
      'error': 'AI parse failed',
      'status': error.status,
      'response': error.data,
    });
  }
  return jsonEncode({
    'error': 'AI parse failed',
    'message': error.toString(),
  });
}
