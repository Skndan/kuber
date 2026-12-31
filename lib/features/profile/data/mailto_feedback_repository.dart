import 'package:kuber/features/profile/domain/feedback_repository.dart';
import 'package:kuber/product/data/feedback.dart';
import 'package:kuber/product/data/support.dart';
import 'package:url_launcher/url_launcher.dart';

class MailtoFeedbackRepository implements FeedbackRepository {
  MailtoFeedbackRepository({
    this.supportEmail = Support.email,
    Future<bool> Function(Uri uri)? launch,
  }) : _launch = launch ?? _launchUrl;

  final String supportEmail;
  final Future<bool> Function(Uri uri) _launch;

  static Future<bool> _launchUrl(Uri uri) => launchUrl(uri);

  @override
  Future<void> sendFeedback({
    required int type,
    required String feedback,
    String? email,
  }) async {
    final typeName =
        feedbackList
            .where((item) => item.id == type)
            .map((item) => item.name)
            .firstOrNull ??
        'Feedback';
    final body = [
      feedback,
      if (email != null && email.isNotEmpty) '',
      if (email != null && email.isNotEmpty) 'Reply to: $email',
    ].join('\n');
    final uri = Uri(
      scheme: 'mailto',
      path: supportEmail,
      queryParameters: {'subject': 'Kuber: $typeName', 'body': body},
    );
    final launched = await _launch(uri);
    if (!launched) {
      throw StateError('Could not open the email app.');
    }
  }

  @override
  Future<void> sendRating({
    required int rating,
    required String feedback,
  }) async {
    final launched = await _launch(Uri.parse(Support.playStoreUrl));
    if (!launched) {
      throw StateError('Could not open the Play Store.');
    }
  }
}
