// lib/core/models/user.dart

class User {
  final int? id;
  final String? userId;
  final String? employeeId;
  final String? organizationId;
  final String name;
  final String email;
  final String? phone;
  final List<Role>? roles;
  final List<String>? permissions;

  User({
    this.id,
    this.userId,
    this.employeeId,
    this.organizationId,
    required this.name,
    required this.email,
    this.phone,
    this.roles,
    this.permissions,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    // Parse roles if present
    List<Role>? roles;
    if (json['roles'] != null) {
      roles = (json['roles'] as List)
          .map((role) => Role.fromJson(role))
          .toList();
    }

    // Parse permissions if present
    List<String>? permissions;
    if (json['permissions'] != null) {
      permissions = List<String>.from(json['permissions']);
    }

    return User(
      id: json['id'],
      userId: json['user_id'],
      employeeId: json['employee_id']?.toString(),
      organizationId: json['organization_id']?.toString(),
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'],
      roles: roles,
      permissions: permissions,
    );
  }

  // Helper method to get all role names
  List<String> get roleNames {
    if (roles == null) return [];
    return roles!.map((role) => role.name).toList();
  }

  // Helper method to get all permissions from roles
  List<String> get allPermissionsFromRoles {
    if (roles == null) return [];
    final permissions = <String>[];
    for (final role in roles!) {
      permissions.addAll(role.permissionNames);
    }
    return permissions.toSet().toList();
  }
}

class Role {
  final int? id;
  final String? organizationId;
  final String name;
  final String? activeStatus;
  final List<Permission>? permissions;

  Role({
    this.id,
    this.organizationId,
    required this.name,
    this.activeStatus,
    this.permissions,
  });

  factory Role.fromJson(Map<String, dynamic> json) {
    List<Permission>? permissions;
    if (json['permissions'] != null) {
      permissions = (json['permissions'] as List)
          .map((permission) => Permission.fromJson(permission))
          .toList();
    }

    return Role(
      id: json['id'],
      organizationId: json['organization_id']?.toString(),
      name: json['name'] ?? '',
      activeStatus: json['active_status'],
      permissions: permissions,
    );
  }

  // Helper method to get permission names
  List<String> get permissionNames {
    if (permissions == null) return [];
    return permissions!.map((permission) => permission.name).toList();
  }
}

class Permission {
  final int? id;
  final String? organizationId;
  final String name;
  final String? module;
  final String? activeStatus;

  Permission({
    this.id,
    this.organizationId,
    required this.name,
    this.module,
    this.activeStatus,
  });

  factory Permission.fromJson(Map<String, dynamic> json) {
    return Permission(
      id: json['id'],
      organizationId: json['organization_id']?.toString(),
      name: json['name'] ?? '',
      module: json['module'],
      activeStatus: json['active_status'],
    );
  }
}