import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// The search field from Figma (search icon, hint, photo-scan and mic icons),
/// used at the top of Categories and Category products.
/// onChanged runs on every letter, so the screen can filter while typing.
class SearchField extends StatelessWidget {
  final String hint;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextEditingController? controller;

  const SearchField({
    super.key,
    this.hint = 'ابحث عن منتجات...',
    this.onChanged,
    this.onSubmitted,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        textInputAction: TextInputAction.search,
        style: const TextStyle(fontSize: 16),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(fontSize: 16, color: AppColors.textHint),
          contentPadding: EdgeInsets.zero,
          prefixIcon: Padding(
            padding: const EdgeInsets.all(14),
            child: Image.asset(
              'assets/images/icons/search.png',
              width: 16,
              height: 16,
            ),
          ),
          suffixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                'assets/images/icons/image-scan.png',
                width: 44,
                height: 44,
              ),
              Image.asset('assets/images/icons/mic.png', width: 44, height: 44),
              const SizedBox(width: 6),
            ],
          ),
        ),
      ),
    );
  }
}
