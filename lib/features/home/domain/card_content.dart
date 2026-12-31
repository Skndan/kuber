/// Labels shown on the dashboard budget card.
class CardContent {
  const CardContent({
    required this.mileage,
    required this.burned,
    required this.daily,
  });

  final String mileage;
  final String burned;
  final String daily;
}

final _content = {
  "Student": const CardContent(
    mileage: 'Monthly Budget',
    burned: 'Today\'s Spend',
    daily: 'Daily Limit',
  ),
  "Salaried": const CardContent(
    mileage: 'Salary Budget',
    burned: 'Today\'s Cost',
    daily: 'Daily Allowance',
  ),
  "Freelancer": const CardContent(
    mileage: 'Project Budget',
    burned: 'Today\'s Expense',
    daily: 'Daily Buffer',
  ),
  "Business Owner": const CardContent(
    mileage: 'Business Budget',
    burned: 'Today\'s Outlay',
    daily: 'Daily Cap',
  ),
  "Homemaker": const CardContent(
    mileage: 'Household Budget',
    burned: 'Today\'s Spend',
    daily: 'Daily Funds',
  ),
  "Retired": const CardContent(
    mileage: 'Pension Budget',
    burned: 'Today\'s Use',
    daily: 'Daily Safe',
  ),
};

CardContent cardContentFor(String persona) =>
    _content[persona] ??
    const CardContent(
      mileage: 'Your Budget',
      burned: 'Burned Today',
      daily: 'Daily Budget',
    );
