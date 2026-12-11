import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Temporary body for screens that are not built yet.
/// Delete it from a screen once you start building that screen.
class ComingSoon extends StatelessWidget {
  final String screenName;
  final String owner;

  const ComingSoon({super.key, required this.screenName, required this.owner});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.construction_rounded, size: 48, color: AppColors.primary300),
          const SizedBox(height: 12),
          Text(screenName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          Text('قيد التطوير - $owner', style: const TextStyle(color: AppColors.textTertiary)),
        ],
      ),
    );
  }
}
