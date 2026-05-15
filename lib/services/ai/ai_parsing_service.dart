import 'package:allflow/data/remote/supabase_task_client.dart';
import 'package:allflow/services/ai/ai_draft_parser.dart';

class AiParsingService {
  AiParsingService(this._remoteClient);
  final SupabaseRemoteClient _remoteClient;

  Future<AiParseResult> parse(String text, {String? imageBase64}) async {
    final json = await _remoteClient.callAiParse(text, imageBase64: imageBase64);
    return AiDraftParser.parseResponse(json);
  }
}
