// OWNER: Person B
// Figma: "Login"
// TODO (Person B):
//  - Form with GlobalKey<FormState>, email and password TextFormFields with validators
//  - "تذكرني" checkbox (setState), "نسيت كلمة المرور؟" link
//  - On valid login: Navigator.pushReplacementNamed(context, AppRoutes.main)
//  - SnackBar when the form is not valid
import 'package:flutter/material.dart';

import '../constants/app_routes.dart';
import '../widgets/coming_soon.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تسجيل الدخول')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Expanded(child: ComingSoon(screenName: 'تسجيل الدخول', owner: 'Person B')),
            // Temporary buttons so both of you can reach the other screens
            ElevatedButton(
              onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.main),
              child: const Text('تسجيل الدخول'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.signup),
              child: const Text('إنشاء حساب جديد'),
            ),
          ],
        ),
      ),
    );
  }
}
