// lib/core/utils/permission_utils.dart

import 'package:flutter/material.dart';
import '../providers/auth_provider.dart';
import 'package:provider/provider.dart';

class PermissionUtils {
  static bool hasPermission(BuildContext context, String permission) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    return authProvider.hasPermission(permission);
  }

  static bool hasAnyPermission(BuildContext context, List<String> permissions) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    return authProvider.hasAnyPermission(permissions);
  }

  static bool hasAllPermissions(BuildContext context, List<String> permissions) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    return authProvider.hasAllPermissions(permissions);
  }

  static Widget conditionalWidget({
    required BuildContext context,
    required String permission,
    required Widget Function() builder,
    Widget? fallback,
  }) {
    if (hasPermission(context, permission)) {
      return builder();
    }
    return fallback ?? const SizedBox.shrink();
  }

  static Widget conditionalWidgetWithAny({
    required BuildContext context,
    required List<String> permissions,
    required Widget Function() builder,
    Widget? fallback,
  }) {
    if (hasAnyPermission(context, permissions)) {
      return builder();
    }
    return fallback ?? const SizedBox.shrink();
  }
}