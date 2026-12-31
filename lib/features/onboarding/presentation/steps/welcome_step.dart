import 'package:flutter/material.dart';
import 'package:kuber/product/components/motion/coin_fall.dart';

class WelcomeStep extends StatelessWidget {
  const WelcomeStep({super.key, required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          "Where did last month's money go?",
          style: Theme.of(context).textTheme.headlineMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        const Text(
          'Answer a few questions and get a money plan built from your answers. Everything stays on your phone.',
          textAlign: TextAlign.center,
        ),
        const Expanded(child: CoinFall(scene: CoinScene.slip)),
        FilledButton(
          onPressed: onStart,
          child: const Text('Build my plan'),
        ),
      ],
    );
  }
}
