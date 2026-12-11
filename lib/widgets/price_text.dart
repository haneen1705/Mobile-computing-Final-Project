import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_strings.dart';
import '../constants/app_theme.dart';

/// The price in green with the old price crossed out next to it (as in Figma).
class PriceText extends StatelessWidget {
  final double price;
  final double? oldPrice;
  final double fontSize;

  const PriceText({
    super.key,
    required this.price,
    this.oldPrice,
    this.fontSize = 16,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '${price.toStringAsFixed(2)} ${AppStrings.currency}',
          style: AppTheme.numbers(fontSize: fontSize, color: AppColors.primary),
        ),
        if (oldPrice != null && oldPrice! > price) ...[
          const SizedBox(width: 6),
          Text(
            oldPrice!.toStringAsFixed(0),
            style: AppTheme.numbers(
              fontSize: fontSize - 4,
              fontWeight: FontWeight.w500,
              color: AppColors.error,
            ).copyWith(decoration: TextDecoration.lineThrough),
          ),
        ],
      ],
    );
  }
}
