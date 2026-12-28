// lib/router/app_router.dart

import 'package:flutter/material.dart';
import '../features/users/screens/user_list_screen.dart'; // Fixed import path
import '../features/auth/screens/dashboard_screen.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/splash_screen.dart';
import '../features/auth/screens/forbidden_screen.dart';

class AppRouter {
  static const String splash = '/';
  static const String login = '/login';
  static const String dashboard = '/dashboard';
  static const String users = '/users';
  static const String forbidden = '/403';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());

      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());

      case dashboard:
        return MaterialPageRoute(builder: (_) => const DashboardScreen());

      case users:
        return MaterialPageRoute(builder: (_) => const UserListScreen());

      case forbidden:
        return MaterialPageRoute(builder: (_) => const ForbiddenScreen());

      default:
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(child: Text('Route not found')),
          ),
        );
    }
  }
}