import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/features/home/presentation/widgets/money_card.dart';
import 'package:kuber/product/db/schema/account.schema.dart';
import 'package:kuber/product/theme/material_theme.dart';

import '../../support/fixture.dart';

Account _account(String name, int type, String icon, int balance) =>
    Account()
      ..name = name
      ..balance = rs(balance)
      ..accountType =
          (AccountType()
            ..id = type
            ..icon = icon);

void main() {
  testWidgets('shows what is left after cash and card spending', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: MaterialTheme().light(),
        home: Scaffold(
          body: SingleChildScrollView(
            child: MoneyCard(
              accounts: [
                _account('HDFC', 4, '🏦', 45200),
                _account('ICICI', 3, '💳', -8300),
                _account('Home loan', 8, '🏠', -900000),
              ],
              spent: rs(12600),
              onTap: () {},
            ),
          ),
        ),
      ),
    );
    expect(find.text('₹36,900'), findsOneWidget);
    expect(find.text('left after ₹12,600 spent this month'), findsOneWidget);
    expect(
      find.text('💳 ₹8,300 owed on cards, already taken off'),
      findsOneWidget,
    );
    expect(find.text('🏠 You owe ₹9,00,000 on loans'), findsOneWidget);
  });
}
