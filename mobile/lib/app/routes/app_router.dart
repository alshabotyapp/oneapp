import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/home/presentation/screens/main_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/home/presentation/screens/map_screen.dart';
import '../../features/store/presentation/screens/store_screen.dart';
import '../../features/cart/presentation/screens/cart_screen.dart';
import '../../features/checkout/presentation/screens/checkout_screen.dart';
import '../../features/orders/presentation/screens/orders_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
// Merchant
import '../../features/merchant/dashboard/presentation/screens/merchant_main_screen.dart';
import '../../features/merchant/dashboard/presentation/screens/merchant_home_screen.dart';
import '../../features/merchant/products/presentation/screens/merchant_products_screen.dart';
import '../../features/merchant/orders/presentation/screens/merchant_orders_screen.dart';
import '../../features/merchant/analytics/presentation/screens/merchant_analytics_screen.dart';
import '../../features/merchant/store_settings/presentation/screens/merchant_store_settings_screen.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/auth/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/auth/register', builder: (_, __) => const RegisterScreen()),
      GoRoute(path: '/checkout', builder: (_, __) => const CheckoutScreen()),
      GoRoute(path: '/store/:id', builder: (context, state) => StoreScreen(storeId: state.pathParameters['id']!)),
      GoRoute(path: '/order/:id', builder: (context, state) => OrderDetailScreen(orderId: state.pathParameters['id']!)),

      // Customer shell
      ShellRoute(
        builder: (context, state, child) => MainScreen(child: child),
        routes: [
          GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
          GoRoute(path: '/map', builder: (_, __) => const MapScreen()),
          GoRoute(path: '/cart', builder: (_, __) => const CartScreen()),
          GoRoute(path: '/orders', builder: (_, __) => const OrdersScreen()),
          GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen()),
        ],
      ),

      // Merchant shell
      ShellRoute(
        builder: (context, state, child) => MerchantMainScreen(child: child),
        routes: [
          GoRoute(path: '/merchant/home', builder: (_, __) => const MerchantHomeScreen()),
          GoRoute(path: '/merchant/products', builder: (_, __) => const MerchantProductsScreen()),
          GoRoute(path: '/merchant/orders', builder: (_, __) => const MerchantOrdersScreen()),
          GoRoute(path: '/merchant/analytics', builder: (_, __) => const MerchantAnalyticsScreen()),
          GoRoute(path: '/merchant/settings', builder: (_, __) => const MerchantStoreSettingsScreen()),
        ],
      ),

      // Merchant sub-screens (outside shell)
      GoRoute(path: '/merchant/products/add', builder: (_, __) => const AddProductScreen()),
      GoRoute(path: '/merchant/products/edit/:id', builder: (context, state) => AddProductScreen(productId: state.pathParameters['id'])),
    ],
  );

  AppRouter._();
}
