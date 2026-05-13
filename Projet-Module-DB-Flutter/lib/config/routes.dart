import 'package:flutter/material.dart';
import '../screens/product_list.dart';
import '../screens/cart_screen.dart';
import '../screens/admin/admin_dashboard.dart';
import '../screens/login_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/admin/product_management_screen.dart';
import '../screens/admin/admin_orders_screen.dart';
import '../screens/client_orders_screen.dart';
import '../screens/admin/admin_analytics_screen.dart';
import '../screens/wishlist_screen.dart';
import '../screens/forgot_password_screen.dart';

class AppRoutes {
  static const String home = '/';
  static const String login = '/login';
  static const String forgotPassword = '/forgot-password';
  static const String cart = '/cart';
  static const String profile = '/profile';
  static const String settings = '/settings';
  static const String orders = '/orders';
  static const String wishlist = '/wishlist';
  
  // Routes d'administration
  static const String adminDashboard = '/admin';
  static const String adminProducts = '/admin/products';
  static const String adminOrders = '/admin/orders';
  static const String adminAnalytics = '/admin/analytics';

  static Map<String, WidgetBuilder> get routes => {
    cart: (ctx) => const CartScreen(),
    login: (ctx) => const LoginScreen(),
    forgotPassword: (ctx) => const ForgotPasswordScreen(),
    profile: (ctx) => const ProfileScreen(),
    settings: (ctx) => const SettingsScreen(),
    orders: (ctx) => const ClientOrdersScreen(),
    orders: (ctx) => const ClientOrdersScreen(),
    wishlist: (ctx) => const WishlistScreen(),
    '/products': (ctx) => const ProductListScreen(),
    
    // Admin
    adminDashboard: (ctx) => const AdminDashboard(),
    adminProducts: (ctx) => const ProductManagementScreen(),
    adminOrders: (ctx) => const AdminOrderListScreen(),
    adminAnalytics: (ctx) => const AdminAnalyticsScreen(),
  };
}
