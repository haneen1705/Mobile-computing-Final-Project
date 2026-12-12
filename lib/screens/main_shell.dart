import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_routes.dart';
import 'categories_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  // The screen shown for each tab, in the same order as the items below.
  final List<Widget> _pages = const [
    HomeScreen(),
    CategoriesScreen(),
    ProfileScreen(),
  ];

  static const String _navIcons = 'assets/images/icons/Nav';

  BottomNavigationBarItem _item(String name, String label) {
    return BottomNavigationBarItem(
      icon: Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Image.asset('$_navIcons/$name-unselected.png', width: 24),
      ),
      activeIcon: Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Image.asset('$_navIcons/$name-selected.png', width: 24),
      ),
      label: label,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack keeps each tab alive, so Home does not reload the API
      // every time you come back to it.
      body: IndexedStack(index: _currentIndex, children: _pages),

      // Round green cart button (bottom left in Arabic)
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, AppRoutes.cart),
        backgroundColor: AppColors.primary,
        elevation: 4,
        shape: const CircleBorder(),
        child: Image.asset(
          'assets/images/icons/shopping-cart.png',
          width: 24,
          height: 24,
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,

      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [BoxShadow(color: Color(0x1A000000), blurRadius: 12)],
        ),
        child: SafeArea(
          top: false,
          child: Stack(
            children: [
              BottomNavigationBar(
                currentIndex: _currentIndex,
                onTap: (index) {
                  setState(() {
                    _currentIndex = index;
                  });
                },
                type: BottomNavigationBarType.fixed,
                backgroundColor: Colors.transparent,
                elevation: 0,
                selectedItemColor: AppColors.primaryMedium,
                unselectedItemColor: AppColors.textTertiary,
                selectedFontSize: 12,
                unselectedFontSize: 12,
                selectedLabelStyle: const TextStyle(
                  fontWeight: FontWeight.w600,
                ),
                items: [
                  _item('home', 'الرئيسية'),
                  _item('categories', 'الفئات'),
                  _item('profile', 'حسابك'),
                ],
              ),
              // The green line under the selected tab. AnimatedAlign slides it
              // to the new tab (an implicit animation).
              // Directional x: -1 = start (right in Arabic), 0 = middle, 1 = end.
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedAlign(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOut,
                    alignment: AlignmentDirectional(-1.0 + _currentIndex, 1),
                    child: FractionallySizedBox(
                      widthFactor: 1 / _pages.length,
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        heightFactor: 1,
                        child: Container(
                          width: 72,
                          height: 3,
                          decoration: BoxDecoration(
                            color: AppColors.primaryMedium,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
