import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../data/shipment_repository.dart';
import '../models/app_user.dart';
import '../providers/admin_shipments_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/customer_shipments_provider.dart';
import '../providers/shipment_details_provider.dart';
import '../screens/admin/admin_home_screen.dart';
import '../screens/customer/customer_home_screen.dart';
import '../screens/customer/shipment_edit_screen.dart';
import '../screens/customer/shipment_form_screen.dart';
import '../screens/login_screen.dart';
import '../screens/register_screen.dart';
import '../screens/shipment_details_screen.dart';
import '../screens/splash_screen.dart';

abstract final class Routes {
  static const splash = '/splash';
  static const login = '/login';
  static const register = '/register';
  static const home = '/home';
  static const admin = '/admin';

  static const newShipment = '$home/new';
  static String customerShipment(int id) => '$home/shipment/$id';
  static String editShipment(int id) => '$home/shipment/$id/edit';
  static String adminShipment(int id) => '$admin/shipment/$id';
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
    // ShellRoute-ийн provider ролийн бүх дэлгэцэд нийтлэг. Гарахад устдаг тул
    // дараагийн хэрэглэгчид өмнөх хүний өгөгдөл харагдахгүй.
    ShellRoute(
      builder: (_, _, child) => ChangeNotifierProvider(
        create: (context) => CustomerShipmentsProvider(
          context.read<ShipmentRepository>(),
          auth.user!,
        )..refresh(),
        child: child,
      ),
      routes: [
        GoRoute(
          path: Routes.home,
          builder: (_, _) => const CustomerHomeScreen(),
          routes: [
            GoRoute(
              path: 'new',
              builder: (context, _) => ShipmentFormScreen(
                onSave: context.read<CustomerShipmentsProvider>().create,
              ),
            ),
            GoRoute(
              path: 'shipment/:id',
              builder: (_, state) =>
                  _withDetails(auth, state, const ShipmentDetailsScreen()),
              routes: [
                GoRoute(
                  path: 'edit',
                  builder: (_, state) =>
                      _withDetails(auth, state, const ShipmentEditScreen()),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
    ShellRoute(
      builder: (_, _, child) => ChangeNotifierProvider(
        create: (context) => AdminShipmentsProvider(
          context.read<ShipmentRepository>(),
          auth.user!,
        )..refresh(),
        child: child,
      ),
      routes: [
        GoRoute(
          path: Routes.admin,
          builder: (_, _) => const AdminHomeScreen(),
          routes: [
            GoRoute(
              path: 'shipment/:id',
              builder: (_, state) =>
                  _withDetails(auth, state, const ShipmentDetailsScreen()),
            ),
          ],
        ),
      ],
    ),
  ],
);

/// Зам дахь :id-тай ачааг уншдаг provider-оор [child]-ийг ороно.
Widget _withDetails(AuthProvider auth, GoRouterState state, Widget child) {
  // Тоо биш id-д 0 өгнө: ийм ачаа байхгүй тул «Ачаа олдсонгүй» гарна.
  final id = int.tryParse(state.pathParameters['id']!) ?? 0;
  return ChangeNotifierProvider(
    create: (context) => ShipmentDetailsProvider(
      context.read<ShipmentRepository>(),
      auth.user!,
      id,
    )..load(),
    child: child,
  );
}
