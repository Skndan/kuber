import 'package:flutter/material.dart';

/// Created by Balaji Malathi on 4/18/2025 at 21:52.
class Spacing {
  static Widget horizontal(double i) {
    return SizedBox(height: 0, width: i,);
  }

  static Widget vertical(double i) {
    return SizedBox(height: i, width: 0,);
  }
}
