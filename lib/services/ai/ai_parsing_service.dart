import 'dart:convert';

import 'package:allflow/data/remote/supabase_task_client.dart';
import 'package:allflow/services/ai/ai_parse_cache_repository.dart';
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
  AiParsingService(
    this._remoteClient, {
    AiParseCacheRepository? cacheRepository,
    DateTime Function()? now,
    int parserVersion = 2,
    String model = 'deepseek-v4-flash',
    Duration timeout = defaultTimeout,
  })  : _cacheRepository = cacheRepository,
        _now = now ?? DateTime.now,
        _parserVersion = parserVersion,
        _model = model,
        _timeout = timeout;

  /// Past this the capture flow falls back to local parsing instead of
  /// leaving the user on the processing overlay over a weak connection.
  static const defaultTimeout = Duration(seconds: 25);

  final SupabaseRemoteClient _remoteClient;
  final AiParseCacheRepository? _cacheRepository;
  final DateTime Function() _now;
  final int _parserVersion;
  final String _model;
  final Duration _timeout;

  Future<AiParseResult> parse(String text, {String? imageBase64}) async {
    final envelope = await parseDetailed(text, imageBase64: imageBase64);
    return envelope.result;
  }

  Future<AiParseEnvelope> parseDetailed(String text,
      {String? imageBase64}) async {
    final hasImage = imageBase64?.trim().isNotEmpty ?? false;
    if (text.trim().isEmpty && !hasImage) {
      throw ArgumentError.value(
        text,
        'text',
        'must contain text or an image',
      );
    }

    final cache = _cacheRepository;
    final cacheKey = imageBase64 == null && cache != null
        ? AiParseCacheRepository.cacheKey(
            sourceText: text,
            currentDate: _now(),
            parserVersion: _parserVersion,
          )
        : null;
    if (cache != null && cacheKey != null) {
      final cached = await cache.get(cacheKey);
      if (cached != null) {
        final json = jsonDecode(cached.resultJson) as Map<String, dynamic>;
        return AiParseEnvelope(
          result: AiDraftParser.parseResponse(json),
          rawResponse: json,
        );
      }
    }

    final json = await _remoteClient
        .callAiParse(text, imageBase64: imageBase64)
        .timeout(_timeout);
    if (cache != null && cacheKey != null) {
      await cache.put(
        inputHash: cacheKey,
        sourceText: text,
        resultJson: jsonEncode(json),
        model: _model,
        parserVersion: _parserVersion,
      );
    }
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
