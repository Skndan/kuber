import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/core/enums/pref.dart';
import 'package:kuber/product/db/db.dart';
import 'package:kuber/view/home/model/card.model.dart';

/// Created by Balaji Malathi on 5/3/2025 at 21:11.
class Content {
  static String invite = 'check out my website https://example.com';

  final Map<String, CardContent> content = {
    "Student": CardContent(
      mileage: 'Monthly Budget',
      burned: 'Today\'s Spend',
      daily: 'Daily Limit',
    ),
    "Salaried": CardContent(
      mileage: 'Salary Budget',
      burned: 'Today\'s Cost',
      daily: 'Daily Allowance',
    ),
    "Freelancer": CardContent(
      mileage: 'Project Budget',
      burned: 'Today\'s Expense',
      daily: 'Daily Buffer',
    ),
    "Business Owner": CardContent(
      mileage: 'Business Budget',
      burned: 'Today\'s Outlay',
      daily: 'Daily Cap',
    ),
    "Homemaker": CardContent(
      mileage: 'Household Budget',
      burned: 'Today\'s Spend',
      daily: 'Daily Funds',
    ),
    "Retired": CardContent(
      mileage: 'Pension Budget',
      burned: 'Today\'s Use',
      daily: 'Daily Safe',
    ),
  };

  Future<String> getPersona() async {
    int uid = LocalManager.instance.getInt(Pref.uid);
    var user = await db.user.get(uid);

    return user?.personaType ?? '';
  }

  Future<CardContent> getCardContent() async {
    String persona = await getPersona();

    return content[persona] ??
        CardContent(
          mileage: 'Your Budget',
          burned: 'Burned Today',
          daily: 'Daily Budget',
        );
  }
}
