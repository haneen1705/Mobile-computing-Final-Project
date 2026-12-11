// OWNER: Person B
// Figma: "Sign up"
// TODO (Person B):
//  - Form with first name, last name, email, password + validators
//  - On success: SnackBar, then go to AppRoutes.main
//  - "تسجيل الدخول" link: Navigator.pop(context)
import 'package:flutter/material.dart';

import '../widgets/coming_soon.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('إنشاء حساب جديد')),
      body: const ComingSoon(screenName: 'إنشاء حساب جديد', owner: 'Person B'),
    );
  }
}
