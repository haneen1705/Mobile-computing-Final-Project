import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_routes.dart';
import '../models/onboarding_item.dart';
import '../widgets/circle_arrow_button.dart';
import '../widgets/page_indicator.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  // Lets the buttons move the PageView (nextPage / previousPage).
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // Height of the white bottom sheet (310 in Figma).
  static const double _sheetHeight = 310;

  bool get _isLastPage => _currentPage == onboardingItems.length - 1;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToLogin() {
    Navigator.pushReplacementNamed(context, AppRoutes.login);
  }

  void _nextPage() {
    _pageController.nextPage(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  void _previousPage() {
    _pageController.previousPage(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final item = onboardingItems[_currentPage];

    return Scaffold(
      backgroundColor: AppColors.white,
      body: Stack(
        children: [
          // 1) Light green glow at the top
          Container(
            height: MediaQuery.sizeOf(context).height * 0.6,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.onboardingTop, AppColors.white],
              ),
            ),
          ),

          // 2) The phone images. They go down behind the sheet, like in Figma.
          Positioned.fill(
            top: 130,
            bottom: _sheetHeight - 150,
            child: PageView.builder(
              controller: _pageController,
              itemCount: onboardingItems.length,
              onPageChanged: (index) {
                setState(() {
                  _currentPage = index;
                });
              },
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Image.asset(
                    onboardingItems[index].image,
                    fit: BoxFit.contain,
                    alignment: Alignment.topCenter,
                  ),
                );
              },
            ),
          ),

          // 3) The white sheet with the curved top
          Align(
            alignment: Alignment.bottomCenter,
            child: ClipPath(
              clipper: _CurvedTopClipper(),
              child: Container(
                height: _sheetHeight,
                width: double.infinity,
                color: AppColors.white,
                padding: const EdgeInsets.fromLTRB(20, 70, 20, 32),
                child: Column(
                  children: [
                    // AnimatedSwitcher fades between the old and new texts.
                    // The Key tells it that the content changed.
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: Column(
                        key: ValueKey(_currentPage),
                        children: [
                          Text(
                            item.title,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              height: 1.3,
                              color: AppColors.primaryMedium,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            item.description,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              height: 1.5,
                              color: AppColors.textTertiary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    PageIndicator(
                      count: onboardingItems.length,
                      currentIndex: _currentPage,
                    ),
                    const Spacer(),
                    _buildButtons(),
                  ],
                ),
              ),
            ),
          ),

          // 4) Skip, at the top start (right side, because the app is RTL)
          // Top padding 60 matches Figma (Skip sits at y = 72 under the status bar).
          Align(
            alignment: AlignmentDirectional.topStart,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(top: 60, start: 8),
              child: TextButton(
                onPressed: _goToLogin,
                child: const Text(
                  'تخطي',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // In RTL the first child of a Row is on the right:
  // right = next arrow (or "ابدأ الآن" on the last page), left = back arrow.
  Widget _buildButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _isLastPage
            ? SizedBox(
                width: 150,
                height: 48,
                child: ElevatedButton(
                  onPressed: _goToLogin,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(150, 48),
                    shape: const StadiumBorder(),
                    textStyle: const TextStyle(
                      fontFamily: 'ElMessiri',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: const Text('ابدأ الآن'),
                ),
              )
            : CircleArrowButton(
                iconPath: 'assets/images/icons/arrow-right.png',
                onPressed: _nextPage,
              ),
        // The back button is hidden on the first page. AnimatedOpacity fades it
        // in and out; IgnorePointer stops taps while it is invisible.
        IgnorePointer(
          ignoring: _currentPage == 0,
          child: AnimatedOpacity(
            opacity: _currentPage == 0 ? 0 : 1,
            duration: const Duration(milliseconds: 300),
            child: CircleArrowButton(
              iconPath: 'assets/images/icons/arrow-left.png',
              filled: false,
              onPressed: _previousPage,
            ),
          ),
        ),
      ],
    );
  }
}

/// Cuts the top of the white sheet into a soft hill, like "Rectangle 378" in Figma.
class _CurvedTopClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    const curveHeight = 48.0;
    final path = Path();
    path.moveTo(0, curveHeight);
    // A curve from the left edge, up through the middle, down to the right edge
    path.quadraticBezierTo(
      size.width / 2,
      -curveHeight,
      size.width,
      curveHeight,
    );
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
