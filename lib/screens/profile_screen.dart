// OWNER: Person B
// Figma: "Profile". Uses the profile assets already exported to the project.
import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_routes.dart';
import '../services/user_session.dart';
import '../services/cart_service.dart';
import '../widgets/product_image.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Future<void> _editProfile(ZadUser user) async {
    if (user.isGuest) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.login,
        (route) => false,
      );
      return;
    }
    var name = user.name;
    var email = user.email;
    var phone = user.phone;
    final formKey = GlobalKey<FormState>();

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('تعديل البيانات'),
        scrollable: true,
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                initialValue: user.name,
                onChanged: (value) => name = value,
                decoration: const InputDecoration(labelText: 'الاسم'),
                validator: (value) =>
                    (value ?? '').trim().isEmpty ? 'أدخل الاسم' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                initialValue: user.email,
                onChanged: (value) => email = value,
                keyboardType: TextInputType.emailAddress,
                textDirection: TextDirection.ltr,
                textAlign: TextAlign.left,
                decoration: const InputDecoration(
                  labelText: 'البريد الإلكتروني',
                ),
                validator: (value) {
                  final email = value?.trim() ?? '';
                  if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
                    return 'أدخل بريدًا إلكترونيًا صحيحًا';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                initialValue: user.phone,
                onChanged: (value) => phone = value,
                keyboardType: TextInputType.phone,
                textDirection: TextDirection.ltr,
                decoration: const InputDecoration(labelText: 'رقم الهاتف'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(dialogContext, true);
              }
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );

    if (mounted && saved == true) {
      UserSession.update(name: name, email: email, phone: phone);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('تم تحديث بيانات الحساب')));
    }
  }

  void _showUnavailable(String title) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: const Text(
          'هذه الميزة غير متصلة بخدمة فعلية في النسخة التجريبية من التطبيق.',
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

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('تسجيل الخروج'),
        content: const Text('هل أنت متأكد أنك تريد تسجيل الخروج؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('تسجيل الخروج'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;
    UserSession.signOut();
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.login,
      (route) => false,
    );
  }

  void _showFavorites() {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: ValueListenableBuilder<int>(
          valueListenable: CartService.changes,
          builder: (context, _, child) {
            final products = CartService.favoriteProducts.values.toList();
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'المفضلة',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                ),
                if (products.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(28),
                    child: Text('لا توجد منتجات مفضلة بعد'),
                  )
                else
                  Flexible(
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: products.length,
                      itemBuilder: (context, index) {
                        final product = products[index];
                        return ListTile(
                          leading: SizedBox(
                            width: 45,
                            height: 45,
                            child: ProductImage(path: product.thumbnail),
                          ),
                          title: Text(product.title),
                          trailing: IconButton(
                            icon: const Icon(
                              Icons.favorite,
                              color: AppColors.error,
                            ),
                            onPressed: () =>
                                CartService.toggleFavorite(product),
                          ),
                          onTap: () {
                            Navigator.pop(ctx);
                            Navigator.pushNamed(
                              this.context,
                              AppRoutes.details,
                              arguments: product,
                            );
                          },
                        );
                      },
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: ValueListenableBuilder<ZadUser>(
      valueListenable: UserSession.current,
      builder: (context, user, child) => SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 183 + MediaQuery.paddingOf(context).top,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    height: 160 + MediaQuery.paddingOf(context).top,
                    decoration: const BoxDecoration(
                      gradient: RadialGradient(
                        center: Alignment.bottomCenter,
                        radius: 1.1,
                        colors: [AppColors.primarySoft, AppColors.primary300],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 28 + MediaQuery.paddingOf(context).top,
                    left: 0,
                    right: 0,
                    child: Text(
                      'الملف الشخصي',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Positioned(
                    top: 136 + MediaQuery.paddingOf(context).top,
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      decoration: const BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(22),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 90 + MediaQuery.paddingOf(context).top,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: SizedBox(
                        width: 114,
                        height: 96,
                        child: Stack(
                          alignment: Alignment.topCenter,
                          children: [
                            const CircleAvatar(
                              radius: 47,
                              backgroundColor: AppColors.white,
                              child: CircleAvatar(
                                radius: 41,
                                backgroundColor: AppColors.surfaceGrey,
                                backgroundImage: AssetImage(
                                  'assets/images/profile_image.png',
                                ),
                              ),
                            ),
                            Positioned(
                              right: 0,
                              bottom: 0,
                              child: Material(
                                color: AppColors.white,
                                shape: const CircleBorder(
                                  side: BorderSide(color: AppColors.border),
                                ),
                                child: InkWell(
                                  customBorder: const CircleBorder(),
                                  onTap: () => _editProfile(user),
                                  child: Padding(
                                    padding: const EdgeInsets.all(10),
                                    child: Image.asset(
                                      'assets/images/icons/profile/edit_profile.png',
                                      width: 20,
                                      height: 20,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Text(
              user.name,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            Text(
              user.isGuest
                  ? 'تصفح كضيف'
                  : (user.phone.isNotEmpty ? user.phone : user.email),
              textAlign: TextAlign.center,
              textDirection: user.isGuest
                  ? TextDirection.rtl
                  : TextDirection.ltr,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 15,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 40, 20, 90),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (user.isGuest) ...[
                    ElevatedButton(
                      onPressed: () => Navigator.pushNamedAndRemoveUntil(
                        context,
                        AppRoutes.login,
                        (route) => false,
                      ),
                      child: const Text('تسجيل الدخول'),
                    ),
                    const SizedBox(height: 16),
                  ],
                  const Text(
                    'بيانات الملف الشخصي',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  _ProfileOption(
                    title: 'العنوان',
                    subtitle: 'غيّر أماكن التوصيل بسهولة',
                    assetPath: 'assets/images/icons/profile/Address.png',
                    fallbackIcon: Icons.location_on_outlined,
                    onTap: () => _showUnavailable('العنوان'),
                  ),
                  _ProfileOption(
                    title: 'سجل الطلبات',
                    subtitle: 'تابع كل طلباتك بسهولة',
                    assetPath: 'assets/images/icons/profile/Order.png',
                    fallbackIcon: Icons.receipt_long_outlined,
                    onTap: () => _showUnavailable('سجل الطلبات'),
                  ),
                  _ProfileOption(
                    title: 'المفضلة',
                    subtitle: 'تابع كل تفضيلاتك في مكان واحد',
                    assetPath: 'assets/images/icons/profile/Favorite.png',
                    fallbackIcon: Icons.favorite_border,
                    onTap: _showFavorites,
                  ),
                  _ProfileOption(
                    title: 'الذكاء الاصطناعي',
                    subtitle: 'شوف كيف التطبيق يتعلم منك عشان يسهّل تسوّقك',
                    assetPath: 'assets/images/icons/profile/AI.png',
                    fallbackIcon: Icons.smart_toy_outlined,
                    onTap: () => _showUnavailable('الذكاء الاصطناعي'),
                  ),
                  _ProfileOption(
                    title: 'اشتراكاتي',
                    subtitle: 'كل اشتراكاتك الشهرية في مكان واحد.',
                    assetPath: 'assets/images/icons/profile/subscription.png',
                    fallbackIcon: Icons.card_membership_outlined,
                    onTap: () => _showUnavailable('اشتراكاتي'),
                  ),
                  _ProfileOption(
                    title: 'الإعدادات',
                    subtitle: 'خصّص تجربتك بالطريقة اللي تناسبك',
                    assetPath: 'assets/images/icons/profile/settings.png',
                    fallbackIcon: Icons.settings_outlined,
                    onTap: () => _showUnavailable('الإعدادات'),
                  ),
                  _ProfileOption(
                    title: 'تسجيل الخروج',
                    subtitle: 'نراك قريبًا. 👋',
                    assetPath: 'assets/images/icons/profile/Logout.png',
                    fallbackIcon: Icons.logout,
                    titleColor: AppColors.error,
                    onTap: _logout,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _ProfileOption extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? assetPath;
  final IconData fallbackIcon;
  final Color titleColor;
  final VoidCallback onTap;

  const _ProfileOption({
    required this.title,
    required this.subtitle,
    required this.fallbackIcon,
    required this.onTap,
    this.assetPath,
    this.titleColor = AppColors.primaryDark,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: AppColors.primary300.withValues(alpha: 0.65),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: titleColor == AppColors.error
                        ? AppColors.errorSoft
                        : AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: assetPath == null
                      ? Icon(
                          fallbackIcon,
                          color: titleColor == AppColors.error
                              ? AppColors.error
                              : AppColors.white,
                        )
                      : Image.asset(
                          assetPath!,
                          fit: BoxFit.contain,
                          color: titleColor == AppColors.error
                              ? AppColors.error
                              : AppColors.white,
                          errorBuilder: (context, error, stackTrace) => Icon(
                            fallbackIcon,
                            color: titleColor == AppColors.error
                                ? AppColors.error
                                : AppColors.white,
                          ),
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: titleColor,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 12,
                          height: 1.5,
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
