import 'package:flutter/material.dart';

import 'section_title.dart';

/// "الماركات" (Brands): a title and a row of brand logos that keeps sliding
/// to the right forever, like a marquee (the Figma prototype moves it
/// linearly for 6 seconds).
///
/// How the endless loop works:
///  - The logos are repeated several times in one long Row.
///  - An AnimationController goes from 0 to 1 again and again (repeat()).
///  - The Row is moved right by value * (width of one set of logos).
///  - When it has moved exactly one set, it jumps back to 0. Because the next
///    set looks the same, the jump can't be seen.
class BrandsRow extends StatefulWidget {
  const BrandsRow({super.key});

  @override
  State<BrandsRow> createState() => _BrandsRowState();
}

// SingleTickerProviderStateMixin gives the controller its "vsync" (a tick
// every frame), the same as on the Splash screen.
class _BrandsRowState extends State<BrandsRow>
    with SingleTickerProviderStateMixin {
  static const List<String> _brands = [
    'assets/images/brands/brand_1.png',
    'assets/images/brands/brand_2.png',
    'assets/images/brands/brand_3.png',
    'assets/images/brands/brand_4.png',
    'assets/images/brands/brand_5.png',
  ];

  static const double _logoSize = 70;
  static const double _gap = 13;

  /// Width of one full set of logos (each logo + the gap after it).
  static final double _setWidth = _brands.length * (_logoSize + _gap);

  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      // One set (415px) in 6 seconds, linear, like the prototype
      duration: const Duration(seconds: 6),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    // Enough copies to cover the screen plus the one set that slides in
    final copies = (screenWidth / _setWidth).ceil() + 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(title: 'الماركات'),
        const SizedBox(height: 8),
        SizedBox(
          height: _logoSize,
          // ClipRect hides the logos that are outside the screen
          child: ClipRect(
            child: OverflowBox(
              // Let the long Row be wider than the screen, glued to the right
              maxWidth: double.infinity,
              alignment: Alignment.centerRight,
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) => Transform.translate(
                  offset: Offset(_controller.value * _setWidth, 0),
                  child: child,
                ),
                // The Row is built once; only the offset changes every frame
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  textDirection: TextDirection.ltr,
                  children: [
                    for (int i = 0; i < copies; i++)
                      for (final brand in _brands) _buildLogo(brand),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLogo(String path) {
    return Padding(
      padding: const EdgeInsets.only(right: _gap),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Image.asset(
          path,
          width: _logoSize,
          height: _logoSize,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
