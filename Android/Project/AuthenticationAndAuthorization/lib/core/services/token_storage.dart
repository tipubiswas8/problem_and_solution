// lib/core/services/token_storage.dart

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TokenStorage {
  static const String _tokenKey = 'auth_token';
  static const String _tokenExpiryKey = 'token_expiry';
  static const String _userIdKey = 'user_id';
  static const String _employeeIdKey = 'employee_id';
  static const String _organizationIdKey = 'organization_id';
  static const String _departmentIdKey = 'department_id';
  static const String _designationIdKey = 'designation_id';
  static const String _employeeNotifyIdKey = 'employee_notify_id';

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  SharedPreferences? _prefs; // Made nullable instead of late
  bool _isInitialized = false;

  // Singleton pattern
  static final TokenStorage _instance = TokenStorage._internal();
  factory TokenStorage() => _instance;
  TokenStorage._internal();

  // Initialize shared preferences
  Future<void> init() async {
    if (!_isInitialized) {
      _prefs = await SharedPreferences.getInstance();
      _isInitialized = true;
    }
  }

  // Ensure prefs is initialized before use
  Future<void> _ensureInitialized() async {
    if (!_isInitialized) {
      await init();
    }
  }

  // Save token securely
  Future<void> saveToken(String token) async {
    await _secureStorage.write(key: _tokenKey, value: token);
  }

  // Get token
  Future<String?> getToken() async {
    return await _secureStorage.read(key: _tokenKey);
  }

  // Delete token
  Future<void> deleteToken() async {
    await _secureStorage.delete(key: _tokenKey);
  }

  // Save token expiry (9 hours from now as in your Vue code)
  Future<void> saveTokenExpiry() async {
    await _ensureInitialized();
    final expiryTime = DateTime.now().add(const Duration(hours: 9)).millisecondsSinceEpoch;
    await _prefs?.setInt(_tokenExpiryKey, expiryTime);
  }

  // Check if token is expired
  Future<bool> isTokenExpired() async {
    await _ensureInitialized();
    final expiry = _prefs?.getInt(_tokenExpiryKey);
    if (expiry == null) return true;
    return DateTime.now().millisecondsSinceEpoch > expiry;
  }

  // Save user-related data
  Future<void> saveUserData({
    required String userId,
    String? employeeId,
    String? organizationId,
    String? departmentId,
    String? designationId,
    String? employeeNotifyId,
  }) async {
    await _ensureInitialized();
    await _prefs?.setString(_userIdKey, userId);
    if (employeeId != null) await _prefs?.setString(_employeeIdKey, employeeId);
    if (organizationId != null) await _prefs?.setString(_organizationIdKey, organizationId);
    if (departmentId != null) await _prefs?.setString(_departmentIdKey, departmentId);
    if (designationId != null) await _prefs?.setString(_designationIdKey, designationId);
    if (employeeNotifyId != null) await _prefs?.setString(_employeeNotifyIdKey, employeeNotifyId);
  }

  // Get user data
  Future<Map<String, String?>> getUserData() async {
    await _ensureInitialized();
    return {
      'userId': _prefs?.getString(_userIdKey),
      'employeeId': _prefs?.getString(_employeeIdKey),
      'organizationId': _prefs?.getString(_organizationIdKey),
      'departmentId': _prefs?.getString(_departmentIdKey),
      'designationId': _prefs?.getString(_designationIdKey),
      'employeeNotifyId': _prefs?.getString(_employeeNotifyIdKey),
    };
  }

  // Get specific user data
  Future<String?> getUserId() async {
    await _ensureInitialized();
    return _prefs?.getString(_userIdKey);
  }

  Future<String?> getEmployeeId() async {
    await _ensureInitialized();
    return _prefs?.getString(_employeeIdKey);
  }

  Future<String?> getOrganizationId() async {
    await _ensureInitialized();
    return _prefs?.getString(_organizationIdKey);
  }

  // Clear all data (logout)
  Future<void> clearAll() async {
    await _secureStorage.deleteAll();
    if (_prefs != null) {
      await _prefs!.clear();
    }
    _isInitialized = false;
    _prefs = null;
  }

  // Check if user is logged in (has valid token)
  Future<bool> isLoggedIn() async {
    final token = await getToken();
    if (token == null) return false;
    return !await isTokenExpired();
  }
}