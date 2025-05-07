import 'dart:math';

import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/core/enums/pref.dart';
import 'package:kuber/product/db/db.dart';

/// Created by Balaji Malathi on 5/5/2025 at 17:31.
class NotificationType {
  final int id;
  final String icon;
  final String name;

  NotificationType({required this.id, required this.icon, required this.name});
}

class NotificationContent {
  final String title;
  final String body;

  NotificationContent({required this.title, required this.body});
}

class NotificationModel {
  List<NotificationType> notificationType = [
    NotificationType(id: 1, name: 'Push', icon: '📨'),
    NotificationType(id: 2, name: 'Alarm', icon: '⏰'),
  ];

  var defaultNotification = NotificationContent(
    title: "Where did your pocket money go?",
    body: "Track your daily spend and stay in control of your budget.",
  );

  final Map<String, List<NotificationContent>> notificationMessages = {
    "Student": [
      NotificationContent(
        title: "Where did your pocket money go?",
        body: "Track your daily spend and stay in control of your budget.",
      ),
      NotificationContent(
        title: "Did you buy snacks or books today?",
        body: "Don’t forget to log your expenses before you forget!",
      ),
      NotificationContent(
        title: "Your wallet deserves a budget too 🎒",
        body: "Add today’s expenses and manage your student life better.",
      ),
      NotificationContent(
        title: "Late-night food cravings?",
        body: "Record that expense—every bite counts!",
      ),
      NotificationContent(
        title: "Stay financially smart in college",
        body: "Track your spending daily with just a tap.",
      ),
    ],
    "Salaried": [
      NotificationContent(
        title: "Salary came, but where did it go?",
        body: "Log your daily expenses to stay on track this month.",
      ),
      NotificationContent(
        title: "Your budget needs you 💼",
        body: "Take a moment to record today’s spending.",
      ),
      NotificationContent(
        title: "Small spends add up quickly",
        body: "Track now and make your salary last longer!",
      ),
      NotificationContent(
        title: "End your workday with a quick check-in",
        body: "Log today’s expenses in just a few seconds.",
      ),
      NotificationContent(
        title: "Make the most of your paycheck",
        body: "Update your expense log for the day!",
      ),
    ],
    "Freelancer": [
      NotificationContent(
        title: "Work done, now track your spend 💻",
        body: "Add your expenses and keep your finances in check.",
      ),
      NotificationContent(
        title: "Every rupee matters when you're freelancing",
        body: "Record your spend to manage cash flow better.",
      ),
      NotificationContent(
        title: "Got paid or made a spend today?",
        body: "Keep your budget up to date with one quick log.",
      ),
      NotificationContent(
        title: "Your client paid you, what did you pay for?",
        body: "Track it now and stay financially sharp.",
      ),
      NotificationContent(
        title: "Balance your hustle with good budgeting",
        body: "Record your expenses now!",
      ),
    ],
    "Business Owner": [
      NotificationContent(
        title: "Track your personal + business spends",
        body: "Stay organized—log today’s expenses.",
      ),
      NotificationContent(
        title: "Smart business starts with smart tracking",
        body: "Don’t forget to update your expenses today.",
      ),
      NotificationContent(
        title: "Daily check-in for better cash flow",
        body: "Record what you spent and where.",
      ),
      NotificationContent(
        title: "Keep your books clean 📒",
        body: "Track today's expenses in just one tap.",
      ),
      NotificationContent(
        title: "Money out? Record it now!",
        body: "Stay aware of every transaction—big or small.",
      ),
    ],
    "Homemaker": [
      NotificationContent(
        title: "Groceries, bills, or lunch out?",
        body: "Log your daily expenses with Kuber.",
      ),
      NotificationContent(
        title: "Running a home needs smart tracking 🏡",
        body: "Take 10 seconds to update your spending today.",
      ),
      NotificationContent(
        title: "Your household deserves a budget too",
        body: "Track your daily spends and stay in control.",
      ),
      NotificationContent(
        title: "Expense reminder for the day",
        body: "Add your purchases now for peace of mind.",
      ),
      NotificationContent(
        title: "Tiny spends, big savings later!",
        body: "Track now and build better habits.",
      ),
    ],
    "Retired": [
      NotificationContent(
        title: "Enjoying retirement, but still spending?",
        body: "Take a moment to log your expenses today.",
      ),
      NotificationContent(
        title: "Stay financially wise in your golden years 🌟",
        body: "Track your daily expenses with ease.",
      ),
      NotificationContent(
        title: "A peaceful mind starts with a clear budget",
        body: "Log what you spent today—it takes seconds.",
      ),
      NotificationContent(
        title: "Keep track, stay stress-free",
        body: "Record your expenses regularly with Kuber.",
      ),
      NotificationContent(
        title: "Another day, another spend?",
        body: "Log it now and maintain your financial clarity.",
      ),
    ],
  };

  Future<String> getPersona() async {
    int uid = int.parse(LocalManager.instance.getString(Pref.uid));
    var user = await db.user.get(0);

    return user?.personaType ?? '';
  }

  Future<NotificationContent> getNotificationContent() async {
    String persona = await getPersona();

    final random = Random();
    final List<NotificationContent>? contents = notificationMessages[persona];

    if (contents == null || contents.isEmpty) {
      return defaultNotification;
    }

    return contents[random.nextInt(contents.length)];
  }
}
