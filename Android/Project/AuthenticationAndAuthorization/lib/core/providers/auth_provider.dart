// lib/core/providers/auth_provider.dart

import 'package:flutter/material.dart';
import '../models/auth_response.dart';
import '../models/user.dart';

class AuthProvider extends ChangeNotifier {
  User? _user;
  List<String> _roles = [];
  List<String> _permissions = [];
  bool _isLoading = false;

  // Getters
  User? get user => _user;
  List<String> get roles => _roles;
  List<String> get permissions => _permissions;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null;

  // Permission check with Set optimization
  Set<String> get _permissionSet => _permissions.toSet();
  Set<String> get _roleSet => _roles.toSet();

  bool hasPermission(String permission) {
    return _permissionSet.contains(permission);
  }

  bool hasAnyPermission(List<String> permissions) {
    return permissions.any((p) => _permissionSet.contains(p));
  }

  bool hasAllPermissions(List<String> permissions) {
    return permissions.every((p) => _permissionSet.contains(p));
  }

  bool hasRole(String role) {
    return _roleSet.contains(role);
  }

  bool hasAnyRole(List<String> roles) {
    return roles.any((r) => _roleSet.contains(r));
  }

  // Set auth data
  void setAuthData(AuthResponse authResponse) {
    _user = authResponse.user;
    _roles = authResponse.allRoles;
    _permissions = authResponse.allPermissions;
    notifyListeners();
  }

  // Clear auth data
  void clearAuth() {
    _user = null;
    _roles = [];
    _permissions = [];
    notifyListeners();
  }

  // Set loading state
  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
}