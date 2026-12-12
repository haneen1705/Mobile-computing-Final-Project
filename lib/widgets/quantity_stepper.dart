import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_theme.dart';

/// The quantity counter from Figma ("Number Input"): [ - ]  2  [ + ]
/// 96 x 32: a grey round minus, the number, and a yellow round plus.
///
/// It only draws the counter; the screen decides what the buttons do,
/// e.g. onIncrease: () => CartService.increase(product).
/// Can be reused in Cart and Product details.
class QuantityStepper extends StatelessWidget {
  final int quantity;
  final VoidCallback onIncrease;
  final VoidCallback onDecrease;

  const QuantityStepper({
    super.key,
    required this.quantity,
    required this.onIncrease,
    required this.onDecrease,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 96,
      height: 32,
      // Forced left-to-right so minus stays on the left and plus on the right,
      // exactly like the Figma, even though the app is Arabic.
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _RoundButton(
              color: AppColors.surfaceGrey,
              onTap: onDecrease,
              child: const Icon(
                Icons.remove,
                size: 16,
                color: AppColors.textTertiary,
              ),
            ),
            Text(
              '$quantity',
              textAlign: TextAlign.center,
              style: AppTheme.numbers(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: AppColors.textPrimary,
              ),
            ),
            _RoundButton(
              color: AppColors.yellowSolid,
              onTap: onIncrease,
              child: Image.asset(
                'assets/images/icons/plus.png',
                width: 18,
                height: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  final Color color;
  final VoidCallback onTap;
  final Widget child;

  const _RoundButton({
    required this.color,
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(width: 32, height: 32, child: Center(child: child)),
      ),
    );
  }
}
