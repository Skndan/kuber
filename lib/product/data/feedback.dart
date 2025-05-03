
/// Created by Balaji Malathi on 5/3/2025 at 20:51.
class FeedbackType {
  final String name;
  final String icon;

  FeedbackType({required this.name, required this.icon});

}

List<FeedbackType> feedbackList = [
  FeedbackType(name: 'Feature request', icon: '💡'),
  FeedbackType(name: 'Missing features', icon: '🔍'),
  FeedbackType(name: 'Difficult to use', icon: '😕'),
  FeedbackType(name: 'Too many bugs', icon: '🐛'),
  FeedbackType(name: 'App is slow', icon: '🐢'),
  FeedbackType(name: 'UI is confusing', icon: '🌀'),
  FeedbackType(name: 'Great performance', icon: '⚡'),
  FeedbackType(name: 'Useful and productive', icon: '📈'),
  FeedbackType(name: 'Love the design', icon: '🎨'),
  FeedbackType(name: 'Other', icon: '📝'),
];
