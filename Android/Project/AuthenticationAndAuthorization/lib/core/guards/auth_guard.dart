// lib/core/guards/auth_guard.dart

import 'package:flutter/material.dart';
import '../providers/auth_provider.dart';
import 'package:provider/provider.dart';


class AuthGuard {
  static Future<bool> checkAuthentication(BuildContext context) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    if (!authProvider.isAuthenticated) {
      // Navigate to login
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/login',
            (route) => false,
      );
      return false;
    }

    return true;
  }

  static bool hasPermission(BuildContext context, String permission) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    return authProvider.hasPermission(permission);
  }

  static bool hasRole(BuildContext context, String role) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    return authProvider.hasRole(role);
  }

  static bool hasAnyPermission(BuildContext context, List<String> permissions) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    return authProvider.hasAnyPermission(permissions);
  }
}