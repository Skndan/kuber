import 'package:go_router/go_router.dart';
import 'package:kuber/app/router/routes.dart';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:lottie/lottie.dart';

/// Created by Balaji Malathi on 5/2/2025 at 17:06.

class YayView extends StatefulWidget {
  final String persona;

  const YayView({super.key, required this.persona});

  @override
  _YayViewState createState() => _YayViewState();
}

class _YayViewState extends State<YayView> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late InAppWebViewController _wontroller;
  bool _isLoaded = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: 10),
    )..repeat();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(Duration(seconds: 1), () {
        _wontroller.reload();
      });

      Future.delayed(Duration(seconds: 5), () {
        if (mounted) context.go(Routes.home);
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        alignment: Alignment.center,
        children: [
          // Rotating radial background
          RotationTransition(
            turns: _controller,
            child: CustomPaint(
              painter: RadialStripPainter(),
              size: Size(context.width, context.height),
            ),
          ),
          AnimatedOpacity(
            opacity: _isLoaded ? 1.0 : 0.0,
            duration: Duration(milliseconds: 300),
            child: InAppWebView(
              initialFile: 'assets/html/confetti.html',
              onWebViewCreated: (controller) {
                _wontroller = controller;
              },
              onLoadStop: (controller, uri) {
                setState(() {
                  _isLoaded = true;
                });
              },
              initialOptions: InAppWebViewGroupOptions(
                crossPlatform: InAppWebViewOptions(
                  transparentBackground: true,
                  disableContextMenu: true,
                  useShouldOverrideUrlLoading: true,
                ),
              ),
            ),
          ),

          // Center content
          PersonaWelcomeMessage(persona: widget.persona),
        ],
      ),
    );
  }
}

class RadialStripPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide * 1.2;
    final paint =
        Paint()
          ..color = Colors.amber.withValues(alpha: 0.1)
          ..style = PaintingStyle.fill;

    const int segmentCount = 12;
    const double angle = 2 * pi / segmentCount;

    for (int i = 0; i < segmentCount; i++) {
      final path = Path();
      final startAngle = angle * i;
      path.moveTo(center.dx, center.dy);
      path.arcTo(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        angle * 0.5, // thinner strips
        false,
      );
      path.close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}

class PersonaWelcomeMessage extends StatefulWidget {
  final String persona; // e.g. "Student"

  const PersonaWelcomeMessage({super.key, required this.persona});

  @override
  State<PersonaWelcomeMessage> createState() => _PersonaWelcomeMessageState();
}

class _PersonaWelcomeMessageState extends State<PersonaWelcomeMessage>
    with TickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String getWelcomeText() {
    final p = widget.persona;
    switch (p) {
      case 'Student':
        return 'Student? We’ve got budgeting tools for campus life!';
      case 'Salaried':
        return 'Maximize your salary with smart tracking & investments.';
      case 'Freelancer':
        return 'Manage variable income with freelance-friendly tools.';
      case 'Business Owner':
        return 'Track expenses & cash flow for your business.';
      case 'Homemaker':
        return 'Household budgeting made simple.';
      case 'Retired':
        return 'Preserve wealth & manage retirement income.';
      default:
        return 'Your financial tools, personalized for you.';
    }
  }

  String _getWelcomeMessage() {
    final p = widget.persona;
    switch (p) {
      case 'Student':
        return 'Welcome, Scholar!';
      case 'Salaried':
        return 'Welcome, Go-getter!';
      case 'Freelancer':
        return 'Welcome, Hustler!';
      case 'Business Owner':
        return 'Welcome, Boss!';
      case 'Homemaker':
        return 'Welcome, Maestro!';
      case 'Retired':
        return 'Welcome, Legend!';
      default:
        return 'Welcome!';
    }
  }

  String getLottie() {
    final p = widget.persona;
    switch (p) {
      case 'Student':
        return 'https://fonts.gstatic.com/s/e/notoemoji/latest/1f393/lottie.json';
      case 'Salaried':
        return 'https://fonts.gstatic.com/s/e/notoemoji/latest/1f4b8/lottie.json';
      case 'Freelancer':
        return 'https://fonts.gstatic.com/s/e/notoemoji/latest/1f680/lottie.json';
      case 'Business Owner':
        return 'https://fonts.gstatic.com/s/e/notoemoji/latest/1f60e/lottie.json';
      case 'Homemaker':
        return 'https://fonts.gstatic.com/s/e/notoemoji/latest/1f483/lottie.json';
      case 'Retired':
        return 'https://fonts.gstatic.com/s/e/notoemoji/latest/1f389/lottie.json';
      default:
        return 'https://fonts.gstatic.com/s/e/notoemoji/latest/1f973/lottie.json';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        Container(
          width: context.width * 0.8,
          decoration: BoxDecoration(
            color: context.colors.surface,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _getWelcomeMessage(),
                style: context.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ).pb(16),
              Text(
                getWelcomeText(),
                textAlign: TextAlign.center,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: context.colors.onSurface.withValues(alpha: 0.5),
                ),
              ).pb(16).phv(16, 0),
              SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ).pa(16),
            ],
          ).pt(64),
        ),
        Positioned(
          top: -100,
          child: Lottie.network(getLottie(), height: 150, width: 150),
        ),
      ],
    );
  }
}
