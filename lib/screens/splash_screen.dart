// OWNER: Person A
// Figma: "Splash Screen 1" and "Splash Screen 2"
// TODO (Person A):
//  - Animate the logo and the green circle with an AnimationController (bonus requirement)
//  - Use Stack for the circle behind the logo
import 'dart:async';

import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_routes.dart';
import '../constants/app_strings.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // After 2 seconds go to onboarding. pushReplacementNamed removes the splash
    // from the history, so the back button does not return to it.
    _timer = Timer(const Duration(seconds: 2), () {
      if (mounted) Navigator.pushReplacementNamed(context, AppRoutes.onboarding);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Text(
          AppStrings.appName,
          style: TextStyle(fontSize: 64, fontWeight: FontWeight.w700, color: AppColors.white),
        ),
      ),
    );
  }
}
