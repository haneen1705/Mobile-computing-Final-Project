import 'package:flutter/foundation.dart';

/// A small in-memory session for the course demo.
/// The project does not have a real authentication backend, so this class keeps
/// the name and email entered on Login / Sign up while the app is running.
class ZadUser {
  final String name;
  final String email;
  final bool isGuest;
  final String phone;

  const ZadUser({
    required this.name,
    required this.email,
    this.isGuest = false,
    this.phone = '',
  });
}

class UserSession {
  UserSession._();

  static final ValueNotifier<ZadUser> current = ValueNotifier<ZadUser>(
    const ZadUser(name: 'زائر زاد', email: '', isGuest: true),
  );

  static String rememberedEmail = '';

  static void signIn(String email, {bool rememberMe = false}) {
    rememberedEmail = rememberMe ? email.trim() : '';
    current.value = ZadUser(name: 'مستخدم زاد', email: email.trim());
  }

  static void register({required String name, required String email}) {
    current.value = ZadUser(name: name.trim(), email: email.trim());
  }

  static void continueAsGuest() {
    current.value = const ZadUser(name: 'زائر زاد', email: '', isGuest: true);
  }

  static void update({
    required String name,
    required String email,
    String phone = '',
  }) {
    current.value = ZadUser(
      name: name.trim(),
      email: email.trim(),
      isGuest: current.value.isGuest,
      phone: phone.trim(),
    );
  }

  static void signOut() => continueAsGuest();
}
