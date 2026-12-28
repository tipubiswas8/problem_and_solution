// lib/core/services/user_service.dart

import 'package:flutter/material.dart';
import '../models/user.dart';
import 'api_client.dart';
import 'api_config.dart';
import '../providers/auth_provider.dart';

class UserService {
  final ApiClient _apiClient = ApiClient.instance;
  final AuthProvider _authProvider;

  UserService(this._authProvider);

  Future<List<User>> getUsers() async {
    try {
      final response = await _apiClient.dio.get(ApiConfig.users);
      final data = response.data as Map<String, dynamic>;

      if (data['success'] == true && data['data'] != null) {
        final usersData = data['data'] as List;
        return usersData.map((user) => User.fromJson(user)).toList();
      }
      return [];
    } catch (e) {
      print('Get users error: $e');
      throw Exception('Failed to load users');
    }
  }

  Future<User> getUser(String id) async {
    try {
      final response = await _apiClient.dio.get('${ApiConfig.users}/$id');
      final data = response.data as Map<String, dynamic>;

      if (data['success'] == true && data['data'] != null) {
        return User.fromJson(data['data']);
      }
      throw Exception('User not found');
    } catch (e) {
      print('Get user error: $e');
      throw Exception('Failed to load user');
    }
  }

  Future<User> createUser(Map<String, dynamic> userData) async {
    try {
      final response = await _apiClient.dio.post(ApiConfig.users, data: userData);
      final data = response.data as Map<String, dynamic>;

      if (data['success'] == true && data['data'] != null) {
        return User.fromJson(data['data']);
      }
      throw Exception('Failed to create user');
    } catch (e) {
      print('Create user error: $e');
      throw Exception('Failed to create user');
    }
  }

  Future<User> updateUser(String id, Map<String, dynamic> userData) async {
    try {
      final response = await _apiClient.dio.put('${ApiConfig.users}/$id', data: userData);
      final data = response.data as Map<String, dynamic>;

      if (data['success'] == true && data['data'] != null) {
        return User.fromJson(data['data']);
      }
      throw Exception('Failed to update user');
    } catch (e) {
      print('Update user error: $e');
      throw Exception('Failed to update user');
    }
  }

  Future<void> deleteUser(String id) async {
    try {
      final response = await _apiClient.dio.delete('${ApiConfig.users}/$id');
      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        throw Exception('Failed to delete user');
      }
    } catch (e) {
      print('Delete user error: $e');
      throw Exception('Failed to delete user');
    }
  }
}