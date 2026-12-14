// OWNER: Person B
// Figma: "Login". Uses the existing app theme, assets and named routes.
import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_routes.dart';
import '../services/user_session.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController(
    text: UserSession.rememberedEmail,
  );
  final _passwordController = TextEditingController();

  bool _rememberMe = UserSession.rememberedEmail.isNotEmpty;
  bool _obscurePassword = true;
  bool _showValidation = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'من فضلك أدخل البريد الإلكتروني';
    final emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
    if (!emailPattern.hasMatch(email)) return 'البريد الإلكتروني غير صحيح';
    return null;
  }

  String? _validatePassword(String? value) {
    final password = value ?? '';
    if (password.trim().isEmpty) return 'من فضلك أدخل كلمة المرور';
    if (password.length < 6) return 'كلمة المرور يجب ألا تقل عن 6 أحرف';
    return null;
  }

  void _login() {
    FocusScope.of(context).unfocus();
    setState(() => _showValidation = true);

    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('يرجى مراجعة البيانات المدخلة')),
        );
      return;
    }

    // Demo authentication: there is no authentication API in this project.
    UserSession.signIn(_emailController.text, rememberMe: _rememberMe);
    Navigator.pushReplacementNamed(context, AppRoutes.main);
  }

  void _continueAsGuest() {
    UserSession.continueAsGuest();
    Navigator.pushReplacementNamed(context, AppRoutes.main);
  }

  void _showForgotPasswordInfo() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('نسيت كلمة المرور؟'),
        content: const Text(
          'استعادة كلمة المرور غير متاحة في النسخة التجريبية من التطبيق.',
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('حسنًا'),
          ),
        ],
      ),
    );
  }

  void _showSocialSignInInfo(String provider) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('تسجيل الدخول باستخدام $provider غير متاح حاليًا'),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: (constraints.maxWidth - 40)
                      .clamp(0.0, 335.0)
                      .toDouble(),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 18),
                      Center(
                        child: Image.asset(
                          'assets/images/logo-colored.png',
                          width: 130,
                          height: 72,
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'تسجيل الدخول',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'هلا بيك في زاد، زادك بين يديك 👋',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 34),
                      Form(
                        key: _formKey,
                        autovalidateMode: _showValidation
                            ? AutovalidateMode.onUserInteraction
                            : AutovalidateMode.disabled,
                        child: Column(
                          children: [
                            TextFormField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              textDirection: TextDirection.ltr,
                              textAlign: TextAlign.right,
                              validator: _validateEmail,
                              decoration: InputDecoration(
                                floatingLabelStyle: const TextStyle(
                                  fontSize: 17,
                                  color: AppColors.textSecondary,
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 16,
                                ),
                                labelText: 'البريد الالكتروني',
                                floatingLabelBehavior:
                                    FloatingLabelBehavior.always,
                                prefixIcon: Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Image.asset(
                                    'assets/images/icons/Mail.png',
                                    width: 24,
                                    height: 20,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                            TextFormField(
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              textDirection: TextDirection.ltr,
                              textAlign: TextAlign.right,
                              validator: _validatePassword,
                              decoration: InputDecoration(
                                floatingLabelStyle: const TextStyle(
                                  fontSize: 17,
                                  color: AppColors.textSecondary,
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                labelText: 'كلمة المرور',
                                floatingLabelBehavior:
                                    FloatingLabelBehavior.always,
                                prefixIcon: const Icon(
                                  Icons.lock_outline_rounded,
                                  color: AppColors.textPrimary,
                                ),
                                suffixIcon: IconButton(
                                  tooltip: _obscurePassword
                                      ? 'إظهار كلمة المرور'
                                      : 'إخفاء كلمة المرور',
                                  onPressed: () => setState(() {
                                    _obscurePassword = !_obscurePassword;
                                  }),
                                  icon: _obscurePassword
                                      ? Image.asset(
                                          'assets/images/icons/pass_outline.png',
                                          width: 24,
                                          height: 20,
                                        )
                                      : const Icon(
                                          Icons.visibility_off_outlined,
                                        ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                SizedBox(
                                  width: 22,
                                  height: 24,
                                  child: Checkbox(
                                    value: _rememberMe,
                                    side: const BorderSide(
                                      color: AppColors.border,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    activeColor: AppColors.primary,
                                    onChanged: (value) => setState(
                                      () => _rememberMe = value ?? false,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                const Text(
                                  'تذكرني',
                                  style: TextStyle(fontSize: 14),
                                ),
                                const Spacer(),
                                TextButton(
                                  onPressed: _showForgotPasswordInfo,
                                  style: TextButton.styleFrom(
                                    foregroundColor: AppColors.primary,
                                    padding: EdgeInsets.zero,
                                  ),
                                  child: const Text(
                                    'نسيت كلمة المرور؟',
                                    style: TextStyle(
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            SizedBox(
                              height: 56,
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _login,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: AppColors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(24),
                                  ),
                                ),
                                child: const Text('تسجيل الدخول'),
                              ),
                            ),
                            const SizedBox(height: 20),
                            SizedBox(
                              height: 56,
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: _continueAsGuest,
                                icon: Image.asset(
                                  'assets/images/icons/Profile.png',
                                  width: 22,
                                  height: 22,
                                ),
                                label: const Text('الدخول كضيف'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.primaryMedium,
                                  side: const BorderSide(
                                    color: AppColors.pattern,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(24),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Row(
                        children: [
                          Expanded(child: Divider(color: AppColors.border)),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 12),
                            child: Text('أو'),
                          ),
                          Expanded(child: Divider(color: AppColors.border)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        textDirection: TextDirection.ltr,
                        children: [
                          _SocialButton(
                            asset: 'assets/images/icons/Icon-google.png',
                            label: 'Google',
                            onTap: () => _showSocialSignInInfo('Google'),
                          ),
                          const SizedBox(width: 24),
                          _SocialButton(
                            asset: 'assets/images/icons/apple-logo.png',
                            label: 'Apple',
                            onTap: () => _showSocialSignInInfo('Apple'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        alignment: WrapAlignment.center,
                        children: [
                          const Text(
                            'ما عندك حساب؟ ',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 15,
                            ),
                          ),
                          TextButton(
                            onPressed: () =>
                                Navigator.pushNamed(context, AppRoutes.signup),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.primaryMedium,
                              padding: EdgeInsets.zero,
                            ),
                            child: const Text(
                              'إنشاء حساب جديد',
                              style: TextStyle(
                                decoration: TextDecoration.underline,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  final String asset;
  final String label;
  final VoidCallback onTap;

  const _SocialButton({
    required this.asset,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      shape: const CircleBorder(side: BorderSide(color: AppColors.border)),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 56,
          height: 56,
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Image.asset(
              asset,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) =>
                  Icon(Icons.login, color: AppColors.primaryMedium),
            ),
          ),
        ),
      ),
    );
  }
}
