import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/core/command/command.dart';
import 'package:kuber/features/profile/domain/feedback_repository.dart';

typedef RatingInput = ({int rating, String feedback});

class FeedbackViewModel extends BaseModel {
  FeedbackViewModel({required FeedbackRepository feedback})
    : _feedback = feedback {
    send = bindCommand(Command1((form) => guard(() => _send(form))));
    rate = bindCommand(
      Command1(
        (input) => guard(
          () => _feedback.sendRating(
            rating: input.rating,
            feedback: input.feedback,
          ),
        ),
      ),
    );
  }

  final FeedbackRepository _feedback;
  late final Command1<void, Map<String, dynamic>> send;
  late final Command1<void, RatingInput> rate;

  Future<void> _send(Map<String, dynamic> form) {
    final type = form['type'];
    final feedback = form['feedback'];
    if (type is! int || feedback is! String || feedback.isEmpty) {
      throw const FormatException('Feedback type and text are required');
    }
    return _feedback.sendFeedback(
      type: type,
      feedback: feedback,
      email: form['email'] as String?,
    );
  }
}
