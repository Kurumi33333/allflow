import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final supportFeedbackRepositoryProvider =
    Provider<SupportFeedbackRepository>((ref) {
  return SupportFeedbackRepository(Supabase.instance.client);
});

class SupportFeedbackRepository {
  const SupportFeedbackRepository(this._client);

  final SupabaseClient _client;

  Future<void> submit({
    required String category,
    required String message,
    String? appVersion,
    String? platform,
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw StateError('An account is required to send feedback.');
    }

    await _client.from('support_feedback').insert({
      'user_id': userId,
      'category': category,
      'message': message.trim(),
      'app_version': appVersion,
      'platform': platform,
    });
  }
}
