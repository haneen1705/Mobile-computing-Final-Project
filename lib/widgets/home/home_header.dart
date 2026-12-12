import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';

/// The top of Home (Figma "Header"): a big green circle with the search field, "تبغي أساعدك؟" and 4 round quick actions
/// sitting on the edge of the circle.
///
/// It is a Stack because the circle, the texts and the round buttons overlap.
class HomeHeader extends StatelessWidget {
  /// Called when the user presses Enter/Search in the search field.
  final ValueChanged<String> onSearch;
  final TextEditingController searchController;

  const HomeHeader({
    super.key,
    required this.onSearch,
    required this.searchController,
  });

  static const double height = 372;
  static const double _circleSize = 513;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    // The quick actions are laid out in a 327px wide box (as in Figma), centered.
    // Each action is 90px wide (circle 60 + room for the label), so we shift it 15px.
    final actionsLeft = (width - 327) / 2;

    return SizedBox(
      height: height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // 1) The big green circle; only its bottom part is on the screen
          Positioned(
            top: -214,
            left: (width - _circleSize) / 2,
            child: Container(
              width: _circleSize,
              height: _circleSize,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
            ),
          ),

          // 2) The search field. The greeting and the address above it are
          // in Home's AppBar (see HomeGreeting), drawn on top of this circle.
          Positioned(top: 122, left: 20, right: 20, child: _buildSearchField()),

          // 3) "تبغي أساعدك؟" with the robot
          Positioned(
            top: 170,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/images/icons/robot-ai.png',
                  width: 47,
                  height: 55,
                ),
                const SizedBox(width: 4),
                const Text(
                  'تبغي أساعدك؟',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.white,
                  ),
                ),
              ],
            ),
          ),

          // 4) The quick actions, placed on the circle's edge (positions from Figma).
          // left/top are physical (not RTL), so they match the Figma frame exactly.
          Positioned(
            top: 214,
            left: actionsLeft + 267 - 15,
            child: const _QuickAction(
              icon: 'healthy-alt.png',
              label: 'بدائل صحية',
            ),
          ),
          Positioned(
            top: 259,
            left: actionsLeft + 187.5 - 15,
            child: const _QuickAction(icon: 'basket.png', label: 'مخزونك'),
          ),
          Positioned(
            top: 259,
            left: actionsLeft + 79.5 - 15,
            child: const _QuickAction(
              icon: 'scan-phone.png',
              label: 'المسح الذكي',
            ),
          ),
          Positioned(
            top: 214,
            left: actionsLeft - 15,
            child: const _QuickAction(icon: 'bell.png', label: 'الإشعارات'),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return SizedBox(
      height: 48,
      child: TextField(
        controller: searchController,
        textInputAction: TextInputAction.search,
        onSubmitted: onSearch,
        style: const TextStyle(fontSize: 16),
        decoration: InputDecoration(
          hintText: 'ابحث عن منتجات...',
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
              // These PNGs have a lot of empty space around the drawing,
              // so they are shown at 44px to make the icon itself ~22px
              // like in Figma.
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

/// One round quick action: a 60px cream circle with an icon and a label under it.
class _QuickAction extends StatelessWidget {
  final String icon;
  final String label;

  const _QuickAction({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    // 90 wide so long labels fit; the circle stays 60 and centered.
    return SizedBox(
      width: 90,
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: const BoxDecoration(
              color: AppColors.aiCard,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Color(0x40000000),
                  offset: Offset(0, 4.7),
                  blurRadius: 4.7,
                ),
              ],
            ),
            padding: const EdgeInsets.all(14),
            child: Image.asset('assets/images/icons/$icon'),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
          ),
        ],
      ),
    );
  }
}
