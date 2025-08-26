import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../models/user.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/client/home_screen.dart';
import '../screens/client/cart_screen.dart';
import '../screens/client/main_screen.dart';
import '../screens/client/orders_screen.dart';
import '../screens/client/payment_screen.dart';
import '../screens/admin/admin_dashboard.dart';
import '../screens/delivery/delivery_dashboard.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/login',
    redirect: (context, state) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final isAuthenticated = authProvider.isAuthenticated;
      final currentUser = authProvider.currentUser;

      // Si non authentifié et pas sur une page d'auth, rediriger vers login
      if (!isAuthenticated && !state.matchedLocation.startsWith('/auth')) {
        return '/login';
      }

      // Si authentifié et sur une page d'auth, rediriger selon le rôle
      if (isAuthenticated && state.matchedLocation.startsWith('/auth')) {
        switch (currentUser?.role) {
          case UserRole.admin:
            return '/admin';
          case UserRole.livreur:
            return '/delivery';
          case UserRole.client:
          default:
            return '/home';
        }
      }

      return null;
    },
    routes: [
      // Routes d'authentification
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),

      // Routes client
      GoRoute(
        path: '/home',
        builder: (context, state) => const ClientMainScreen(),
      ),
      GoRoute(
        path: '/cart',
        builder: (context, state) => const CartScreen(),
      ),
      GoRoute(
        path: '/orders',
        builder: (context, state) => const OrdersScreen(),
      ),
      GoRoute(
        path: '/payment/:orderId',
        builder: (context, state) {
          final orderId = state.pathParameters['orderId']!;
          return PaymentScreen(orderId: orderId);
        },
      ),

      // Routes administrateur
      GoRoute(
        path: '/admin',
        builder: (context, state) => const AdminDashboard(),
      ),

      // Routes livreur
      GoRoute(
        path: '/delivery',
        builder: (context, state) => const DeliveryDashboard(),
      ),
    ],
  );
}