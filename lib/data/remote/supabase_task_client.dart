import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseRemoteClient {
  SupabaseRemoteClient(this._client);
  final SupabaseClient _client;

  Future<Map<String, dynamic>> callAiParse(String text,
      {String? imageBase64}) async {
    final response = await _client.functions.invoke(
      'ai-parse',
      body: {
        'text': text,
        if (imageBase64 != null) 'imageBase64': imageBase64,
      },
    );
    if (response.status != 200) {
      throw Exception('AI parse failed: ${response.status}');
    }
    return response.data as Map<String, dynamic>;
  }

  SupabaseClient get client => _client;
}
