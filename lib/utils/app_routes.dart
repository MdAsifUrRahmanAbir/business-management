import 'package:get/get.dart';
import 'package:smart_business_manager/views/splash_screen.dart';
import 'package:smart_business_manager/views/auth/login_screen.dart';
import 'package:smart_business_manager/views/auth/registration_screen.dart';
import 'package:smart_business_manager/views/dashboard/dashboard_screen.dart';
import 'package:smart_business_manager/views/products/category_screen.dart';
import 'package:smart_business_manager/views/products/product_screen.dart';
import 'package:smart_business_manager/views/sales/cart_screen.dart';
import 'package:smart_business_manager/views/sales/checkout_screen.dart';
import 'package:smart_business_manager/views/customers/customer_screen.dart';
import 'package:smart_business_manager/views/subscription/subscription_screen.dart';
import 'package:smart_business_manager/views/settings/settings_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String registration = '/registration';
  static const String dashboard = '/dashboard';
  static const String categories = '/categories';
  static const String products = '/products';
  static const String cart = '/cart';
  static const String checkout = '/checkout';
  static const String customers = '/customers';
  static const String subscription = '/subscription';
  static const String settings = '/settings';

  static List<GetPage> routes = [
    GetPage(
      name: splash,
      page: () => SplashScreen(),
    ),
    GetPage(
      name: login,
      page: () => LoginScreen(),
    ),
    GetPage(
      name: registration,
      page: () => RegistrationScreen(),
    ),
    GetPage(
      name: dashboard,
      page: () => DashboardScreen(),
    ),
    GetPage(
      name: categories,
      page: () => CategoryScreen(),
    ),
    GetPage(
      name: products,
      page: () => ProductScreen(),
    ),
    GetPage(
      name: cart,
      page: () => CartScreen(),
    ),
    GetPage(
      name: checkout,
      page: () => CheckoutScreen(),
    ),
    GetPage(
      name: customers,
      page: () => CustomerScreen(),
    ),
    GetPage(
      name: subscription,
      page: () => SubscriptionScreen(),
    ),
    GetPage(
      name: settings,
      page: () => SettingsScreen(),
    ),
  ];
}

