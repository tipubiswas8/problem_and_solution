// lib/core/models/auth_response.dart

import 'user.dart';

class AuthResponse {
  final User user;
  final List<String> allRoles;
  final List<String> allPermissions;

  AuthResponse({
    required this.user,
    required this.allRoles,
    required this.allPermissions,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    // Extract user data
    final userData = json['user'];

    // Extract allRoles from response
    List<String> allRoles = [];
    if (json['allRoles'] != null) {
      allRoles = List<String>.from(json['allRoles']);
    }

    // Extract allPermissions from response
    List<String> allPermissions = [];
    if (json['allPermissions'] != null) {
      allPermissions = List<String>.from(json['allPermissions']);
    }

    return AuthResponse(
      user: User.fromJson(userData),
      allRoles: allRoles,
      allPermissions: allPermissions,
    );
  }
}