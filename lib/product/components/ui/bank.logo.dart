import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:kuber/core/extensions/widget_extension.dart';

/// Created by Balaji Malathi on 4/24/2025 at 14:44.
class BankLogo extends StatelessWidget {
  final String bank;

  const BankLogo({super.key, required this.bank});

  @override
  Widget build(BuildContext context) {
    return bank == 'cash'
        ? Text('💵', style: Theme.of(context).textTheme.headlineLarge).pa(16)
        : SvgPicture.asset(bank, width: 40, height: 40).pa(16);
  }
}

class Bank {
  static String iob = "assets/svg/bank/iob.svg";
}
