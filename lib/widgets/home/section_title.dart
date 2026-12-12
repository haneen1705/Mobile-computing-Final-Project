import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';

/// A section heading on Home ("عروض اليوم", "الماركات"...): 18px SemiBold.
/// [trailing] is an optional widget shown next to the title (e.g. the countdown).
class SectionTitle extends StatelessWidget {
  final String title;
  final Widget? trailing;

  const SectionTitle({super.key, required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              height: 26 / 18,
              color: AppColors.textPrimary,
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 12), trailing!],
        ],
      ),
    );
  }
}
