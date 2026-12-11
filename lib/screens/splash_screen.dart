// How it works:
// One AnimationController runs for 2 seconds (value goes from 0.0 to 1.0).
// Three animations read from it, each in its own part of the time (Interval):
//   0.0 - 0.5  the green circle grows from the center until it fills the screen
//   0.4 - 1.0  the logo shrinks from 1.8x to its normal size (like Splash 2 -> 1)
//   0.4 - 0.8  the logo fades in
// When the controller finishes, we wait a moment and go to onboarding.
import 'dart:math';

import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_routes.dart';
import '../constants/app_strings.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _circleScale;
  late Animation<double> _logoScale;
  late Animation<double> _logoOpacity;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    // 0 -> 1: the circle grows from nothing to full size
    _circleScale = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.5, curve: Curves.easeOutCubic),
    );

    // 1.8 -> 1: the logo starts big and settles to its real size
    _logoScale = Tween<double>(begin: 1.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.4, 1.0, curve: Curves.easeOutBack),
      ),
    );

    // 0 -> 1: the logo goes from invisible to fully visible
    _logoOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.4, 0.8, curve: Curves.easeIn),
    );

    // Start the animation, and when it ends go to onboarding.
    _controller.forward().then((_) async {
      await Future.delayed(const Duration(milliseconds: 600));
      // mounted = this screen is still on the screen (the user did not leave)
      if (mounted) {
        Navigator.pushReplacementNamed(context, AppRoutes.onboarding);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final diameter = sqrt(pow(screen.width, 2) + pow(screen.height, 2));

    return Scaffold(
      backgroundColor: AppColors.white,
      // AnimatedBuilder rebuilds only this part on every frame of the animation.
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Stack(
            alignment: Alignment.center,
            children: [
              // 1) The growing green circle (OverflowBox lets it be bigger than the screen)
              OverflowBox(
                maxWidth: diameter,
                maxHeight: diameter,
                child: Transform.scale(
                  scale: _circleScale.value,
                  child: Container(
                    width: diameter,
                    height: diameter,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [AppColors.splashTop, AppColors.splashBottom],
                      ),
                    ),
                  ),
                ),
              ),
              // 2) The logo, scaling and fading in
              Opacity(
                opacity: _logoOpacity.value,
                child: Transform.scale(scale: _logoScale.value, child: child),
              ),
            ],
          );
        },
        // The logo is built once and reused on every frame (better performance).
        child: Image.asset(
          'assets/images/Logo.png',
          width: 260,
          semanticLabel: AppStrings.appName,
        ),
      ),
    );
  }
}
