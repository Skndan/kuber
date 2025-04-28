/// Created by Balaji Malathi on 4/28/2025 at 20:00.
List<PeriodItem> periodList = [
  PeriodItem(icon: '🌳', name: 'Yearly', value: 'yearly'),
  PeriodItem(icon: '🌷', name: 'Monthly', value: 'monthly'),
  PeriodItem(icon: '🍃', name: 'Weekly', value: 'weekly'),
  PeriodItem(icon: '🌱', name: 'Daily', value: 'daily'),
];


class PeriodItem {
  final String icon;
  final String name;
  final String value;

  const PeriodItem({
    required this.icon,
    required this.name,
    required this.value,
  });
}
