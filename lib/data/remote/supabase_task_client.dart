import 'package:supabase_flutter/supabase_flutter.dart';

class AiParseRemoteException implements Exception {
  const AiParseRemoteException({
    required this.status,
    required this.data,
  });

  final int status;
  final Object? data;

  @override
  String toString() => 'AI parse failed: $status';
}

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
      throw AiParseRemoteException(
        status: response.status,
        data: response.data,
      );
    }
    return response.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> callAiClassifyTask({
    required String title,
    String? note,
    String? sourceText,
    String? dueAtIso,
  }) async {
    final response = await _client.functions.invoke(
      'ai-parse',
      body: {
        'mode': 'category',
        'title': title,
        if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
        if (sourceText != null && sourceText.trim().isNotEmpty)
          'sourceText': sourceText.trim(),
        if (dueAtIso != null) 'due_at': dueAtIso,
      },
    );
    if (response.status != 200) {
      throw AiParseRemoteException(
        status: response.status,
        data: response.data,
      );
    }
    return response.data as Map<String, dynamic>;
  }

  SupabaseClient get client => _client;
}
