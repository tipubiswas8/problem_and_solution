// lib/core/services/auth_service.dart

import '../models/auth_response.dart';
import '../models/login_request.dart';
import 'api_client.dart';
import 'api_config.dart';
import 'token_storage.dart';
import '../providers/auth_provider.dart';

class AuthService {
  final ApiClient _apiClient = ApiClient.instance;
  final TokenStorage _tokenStorage = TokenStorage();
  final AuthProvider _authProvider; // Changed: now received via constructor

  // Modified constructor to accept AuthProvider instance
  AuthService(this._authProvider) {
    // Ensure token storage is initialized
    _initializeStorage();
  }

  Future<void> _initializeStorage() async {
    await _tokenStorage.init();
  }

  Future<AuthResponse?> login(LoginRequest request) async {
    try {
      final response = await _apiClient.dio.post(ApiConfig.login, data: request.toJson());

      final data = response.data as Map<String, dynamic>;

      if (data['success'] == true && data['data'] != null) {
        final authData = data['data'];
        final token = authData['token'] as String;

        // Save token
        await _apiClient.setAuthToken(token);

        // Save user data
        await _tokenStorage.saveUserData(
          userId: authData['id']?.toString() ?? '',
          employeeId: authData['hr_employee_id']?.toString(),
          organizationId: authData['su_organization_id']?.toString(),
          departmentId: authData['su_department_id']?.toString(),
          designationId: authData['su_designation_id']?.toString(),
          employeeNotifyId: authData['id']?.toString(),
        );

        // Fetch user details
        final userResponse = await getCurrentUser();
        if (userResponse != null) {
          return userResponse;
        }
      }

      return null;
    } catch (e) {
      print('Login error: $e');
      return null;
    }
  }

  Future<AuthResponse?> getCurrentUser() async {
    try {
      final response = await _apiClient.dio.get(ApiConfig.me);
      final data = response.data as Map<String, dynamic>;

      print('Success: ${data['success']}');
      print('Message: ${data['message']}');

      if (data['success'] == true && data['data'] != null) {
        final responseData = data['data'];

        // Print for debugging
        print('User Name: ${responseData['user']['name']}');
        print('User Email: ${responseData['user']['email']}');
        print('All Roles: ${responseData['allRoles']}');
        print('All Permissions: ${responseData['allPermissions']}');

        final authResponse = AuthResponse.fromJson(responseData);
        _authProvider.setAuthData(authResponse);
        return authResponse;
      }

      return null;
    } catch (e) {
      print('Get current user error: $e');
      return null;
    }
  }

  Future<bool> logout() async {
    try {
      await _apiClient.dio.post(ApiConfig.logout);
    } catch (e) {
      print('Logout error: $e');
    } finally {
      await _apiClient.clearAuth();
      _authProvider.clearAuth();
    }
    return true;
  }

  Future<bool> isAuthenticated() async {
    await _tokenStorage.init(); // Ensure initialized
    return await _tokenStorage.isLoggedIn();
  }
}