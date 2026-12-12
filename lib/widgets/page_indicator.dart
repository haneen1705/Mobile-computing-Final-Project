import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// The 3 dots under the onboarding text (Figma "Loader").
/// The active dot is bigger and darker. AnimatedContainer animates the change
/// by itself whenever currentIndex changes (implicit animation).
class PageIndicator extends StatelessWidget {
  final int count;
  final int currentIndex;

  const PageIndicator({
    super.key,
    required this.count,
    required this.currentIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(count, (index) {
        final isActive = index == currentIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          width: isActive ? 12 : 9,
          height: isActive ? 12 : 9,
          decoration: BoxDecoration(
            color: isActive ? AppColors.primaryMedium : AppColors.primary300,
            shape: BoxShape.circle,
          ),
        );
      }),
    );
  }
}
