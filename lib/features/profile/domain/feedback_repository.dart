abstract interface class FeedbackRepository {
  Future<void> sendFeedback({
    required int type,
    required String feedback,
    String? email,
  });
  Future<void> sendRating({required int rating, required String feedback});
}
