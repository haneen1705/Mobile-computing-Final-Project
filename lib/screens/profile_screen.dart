// OWNER: Person B
// Figma: "Profile"
// TODO (Person B):
//  - Avatar, name and email at the top (Stack for the edit icon on the avatar)
//  - List of setting Cards (orders, addresses, language, help...)
//  - Logout card: AlertDialog, then Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (route) => false)
import 'package:flutter/material.dart';

import '../widgets/coming_soon.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('حسابك')),
      body: const ComingSoon(screenName: 'حسابك', owner: 'Person B'),
    );
  }
}
