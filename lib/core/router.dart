import 'package:go_router/go_router.dart';

import '../models/app_user.dart';
import '../providers/auth_provider.dart';
import '../screens/admin/admin_home_screen.dart';
import '../screens/customer/customer_home_screen.dart';
import '../screens/login_screen.dart';
import '../screens/register_screen.dart';
import '../screens/splash_screen.dart';

abstract final class Routes {
  static const splash = '/splash';
  static const login = '/login';
  static const register = '/register';
  static const home = '/home';
  static const admin = '/admin';
}

/// [location] руу орох гэж буй хүнийг хаашаа явуулахыг шийднэ.
/// null бол хэвээр нь оруулна.
String? redirectFor({
  required bool isReady,
  required AppUser? user,
  required String location,
}) {
  if (!isReady) return location == Routes.splash ? null : Routes.splash;

  if (user == null) {
    final isPublic = location == Routes.login || location == Routes.register;
    return isPublic ? null : Routes.login;
  }

  // Роль бүр зөвхөн өөрийн замын доор явна. Бусад бүх зам нүүр рүү буцна.
  final home = user.isAdmin ? Routes.admin : Routes.home;
  final isAllowed = location == home || location.startsWith('$home/');
  return isAllowed ? null : home;
}

GoRouter createRouter(AuthProvider auth) => GoRouter(
  initialLocation: Routes.splash,
  // Нэвтрэх, гарах бүрд redirect дахин ажиллана.
  refreshListenable: auth,
  redirect: (context, state) => redirectFor(
    isReady: auth.isReady,
    user: auth.user,
    location: state.matchedLocation,
  ),
  routes: [
    GoRoute(path: Routes.splash, builder: (_, _) => const SplashScreen()),
    GoRoute(path: Routes.login, builder: (_, _) => const LoginScreen()),
    GoRoute(path: Routes.register, builder: (_, _) => const RegisterScreen()),
    GoRoute(path: Routes.home, builder: (_, _) => const CustomerHomeScreen()),
    GoRoute(path: Routes.admin, builder: (_, _) => const AdminHomeScreen()),
  ],
);
