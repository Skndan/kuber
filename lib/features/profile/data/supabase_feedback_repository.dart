import 'package:supabase_flutter/supabase_flutter.dart' hide User;
import 'package:kuber/features/profile/domain/feedback_repository.dart';

class SupabaseFeedbackRepository implements FeedbackRepository {
  SupabaseFeedbackRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<void> sendFeedback({
    required int type,
    required String feedback,
    String? email,
  }) => _client.from('feedback').insert({
    'type': type,
    'feedback': feedback,
    'email': email,
    'created_at': DateTime.now().toIso8601String(),
  });

  @override
  Future<void> sendRating({required int rating, required String feedback}) =>
      _client.from('rating').insert({
        'rating': rating,
        'feedback': feedback,
        'created_at': DateTime.now().toIso8601String(),
      });
}
