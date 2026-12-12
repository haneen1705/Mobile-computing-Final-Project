import 'dart:async';

import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';

/// The banners slider on Home (Figma "ADS"): a PageView that moves to the next
/// banner by itself every 4 seconds, with dots under it.
class AdsCarousel extends StatefulWidget {
  const AdsCarousel({super.key});

  @override
  State<AdsCarousel> createState() => _AdsCarouselState();
}

class _AdsCarouselState extends State<AdsCarousel> {
  // viewportFraction 0.9 shows a small part of the next banner, like the Figma
  final PageController _controller = PageController(viewportFraction: 0.9);
  int _currentPage = 0;
  Timer? _autoPlay;

  // The 3 banners, in order (first = the one on the right in RTL)
  static const List<_AdData> _ads = [
    _AdData(
      background: Color(0xFFFDEAD7),
      image: 'assets/images/ads/ad-1.png',
      imageCovers: true,
      title: 'عروض الصيف',
      subtitle: 'تخفيض لحد 60% على منتجات السوبرماركت',
      textColor: AppColors.textPrimary,
      buttonColor: AppColors.primary,
      buttonTextColor: AppColors.white,
    ),
    _AdData(
      background: Color(0xFFD7FFD4),
      image: 'assets/images/ads/ad-2.png',
      title: 'استمتع بعروض تصل ل30%',
      subtitle: 'بداية من 5 ديسمبر 2025',
      textColor: AppColors.textPrimary,
      buttonColor: AppColors.primary,
      buttonTextColor: AppColors.white,
    ),
    _AdData(
      background: Color(0xFF0CA201),
      image: 'assets/images/ads/ad-3.png',
      title: 'استمتع بعروض تصل ل30%',
      subtitle: 'بداية من 5 ديسمبر 2025',
      textColor: AppColors.white,
      buttonColor: AppColors.white,
      buttonTextColor: AppColors.primaryMedium,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _autoPlay = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!_controller.hasClients) return;
      final next = (_currentPage + 1) % _ads.length;
      _controller.animateToPage(
        next,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _autoPlay?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 132,
          child: PageView.builder(
            controller: _controller,
            itemCount: _ads.length,
            onPageChanged: (index) => setState(() => _currentPage = index),
            itemBuilder: (context, index) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 7),
              child: _AdBanner(ad: _ads[index]),
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Dots: the active one is a 16x3 green bar (AnimatedContainer animates the change)
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_ads.length, (index) {
            final isActive = index == _currentPage;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: isActive ? 16 : 4,
              height: isActive ? 3 : 4,
              decoration: BoxDecoration(
                color: isActive ? AppColors.primary : AppColors.textTertiary,
                borderRadius: BorderRadius.circular(100),
              ),
            );
          }),
        ),
      ],
    );
  }
}

/// The data of one banner.
class _AdData {
  final Color background;
  final String image;
  final bool
  imageCovers; // true: the image fills the banner; false: it sits on the left
  final String title;
  final String subtitle;
  final Color textColor;
  final Color buttonColor;
  final Color buttonTextColor;

  const _AdData({
    required this.background,
    required this.image,
    required this.title,
    required this.subtitle,
    required this.textColor,
    required this.buttonColor,
    required this.buttonTextColor,
    this.imageCovers = false,
  });
}

/// One banner: texts and "اكتشف الآن" on the left half, the picture on the right.
/// Positioned uses physical left/right, so the layout matches the Figma in RTL too.
class _AdBanner extends StatelessWidget {
  final _AdData ad;

  const _AdBanner({required this.ad});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Container(
        color: ad.background,
        child: Stack(
          children: [
            if (ad.imageCovers)
              Positioned.fill(child: Image.asset(ad.image, fit: BoxFit.cover))
            else
              Positioned(
                right: 12,
                top: 8,
                bottom: 8,
                child: Image.asset(ad.image, width: 120, fit: BoxFit.contain),
              ),
            Positioned(
              left: 16,
              top: 0,
              bottom: 0,
              width: 160,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    ad.title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: ad.textColor,
                    ),
                  ),
                  Text(
                    ad.subtitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 10, color: ad.textColor),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    height: 24,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: ad.buttonColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'اكتشف الآن',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: ad.buttonTextColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
