import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Shown by a FutureBuilder while waiting for the API.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(color: AppColors.primary),
    );
  }
}
