import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// The round 48x48 arrow button from Figma ("Btn arrow").
/// filled: true  -> green circle with a white arrow (next)
/// filled: false -> white circle with a green border and a green arrow (back)
class CircleArrowButton extends StatelessWidget {
  final String iconPath;
  final bool filled;
  final VoidCallback onPressed;

  const CircleArrowButton({
    super.key,
    required this.iconPath,
    required this.onPressed,
    this.filled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: filled ? AppColors.primary : AppColors.white,
      shape: CircleBorder(
        side: filled
            ? BorderSide.none
            : const BorderSide(color: AppColors.primaryMedium),
      ),
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Image.asset(iconPath, width: 24, height: 24),
        ),
      ),
    );
  }
}
