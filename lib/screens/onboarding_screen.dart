// OWNER: Person A
// Figma: "On-boarding 1", "On-boarding 2", "On-boarding 3"
// TODO (Person A):
//  - PageView with the 3 pages (image, title, text)
//  - Dots indicator with AnimatedContainer (implicit animation): the active dot is wider
//  - "تخطي" (Skip) and the last page button go to AppRoutes.login
import 'package:flutter/material.dart';

import '../constants/app_routes.dart';
import '../widgets/coming_soon.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          TextButton(
            onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.login),
            child: const Text('تخطي'),
          ),
        ],
      ),
      body: const ComingSoon(screenName: 'التعريف بالتطبيق', owner: 'Person A'),
    );
  }
}
