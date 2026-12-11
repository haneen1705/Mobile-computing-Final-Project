/// All route names in one place.
/// Use Navigator.pushNamed(context, AppRoutes.details, arguments: product)
/// instead of typing '/details' by hand, so a typo becomes a compile error.
class AppRoutes {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String main = '/main'; // BottomNavigationBar shell
  static const String details = '/details'; // arguments: Product
  static const String categoryProducts = '/category'; // arguments: Category
  static const String cart = '/cart'; // also a tab in MainShell
}
