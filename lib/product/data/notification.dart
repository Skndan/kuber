/// Created by Balaji Malathi on 5/5/2025 at 17:31.
class NotificationType {
  final int id;
  final String icon;
  final String name;

  NotificationType({required this.id, required this.icon, required this.name});
}

List<NotificationType> notificationType = [
  NotificationType(id: 1, name: 'Push', icon: '📨'),
  NotificationType(id: 2, name: 'Alarm', icon: '⏰'),
];
