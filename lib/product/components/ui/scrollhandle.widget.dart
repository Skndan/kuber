import 'package:flutter/material.dart';

/// Created by Balaji Malathi on 4/28/2025 at 18:09.
class ScrollHandle extends StatelessWidget {
  const ScrollHandle({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Center(
        child: Container(
          width: 60,
          height: 5,
          decoration: BoxDecoration(
            color: Colors.grey[400],
            borderRadius: BorderRadius.circular(2.5),
          ),
        ),
      ),
    );
  }
}
