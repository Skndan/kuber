/// Created by Balaji Malathi on 4/19/2025 at 15:55.
///
class OnboardingContents {
  final String title;
  final String image;
  final String desc;

  OnboardingContents({
    required this.title,
    required this.image,
    required this.desc,
  });
}

List<OnboardingContents> contents = [
  OnboardingContents(
    title: "Track Every Rupee, Effortlessly",
    image: "assets/image/slider_1.png",
    // image: "A wallet with rupee coins, bills, and a phone showing a chart", // Theme
    desc: "Automatically detect UPI, SMS, and email-based transactions. Stay on top of your expenses without lifting a finger.",
  ),
  OnboardingContents(
    title: "Offline First. Always Synced.",
    image: "assets/image/slider_2.png",
    // image: "A split screen showing offline notes syncing with a cloud and database", // Theme
    desc: "Record and manage expenses offline. Your data syncs securely with the cloud when you're back online—no interruptions.",
  ),
  OnboardingContents(
    title: "Built Just For You",
    image: "assets/image/slider_3.png",
    // image: "A mobile screen showing a customizable dashboard with draggable widgets", // Theme
    desc: "Get a personalized dashboard, AI-generated categories, and insights tailored to your lifestyle and spending habits.",
  ),
  OnboardingContents(
    title: "Smart Reminders & Insights",
    image: "assets/image/slider_4.png",
    // image: "A phone reminding someone to log expense with a chart showing spend spikes", // Theme
    desc: "Daily reminders, weekly reports, and intelligent nudges help you build mindful spending habits—without the stress.",
  ),
];
