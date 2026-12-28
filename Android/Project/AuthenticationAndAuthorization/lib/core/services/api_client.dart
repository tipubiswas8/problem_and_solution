// lib/core/services/api_client.dart

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'api_config.dart';
import 'token_storage.dart';

class ApiClient {
  static ApiClient? _instance;
  late Dio _dio;
  final TokenStorage _tokenStorage = TokenStorage();

  ApiClient._internal() {
    _dio = Dio(ApiConfig.baseOptions);
    _setupInterceptors();
  }

  static ApiClient get instance {
    _instance ??= ApiClient._internal();
    return _instance!;
  }

  void _setupInterceptors() {
    // Add auth token interceptor
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _tokenStorage.getToken();
        if (token != null && !await _tokenStorage.isTokenExpired()) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onError: (error, handler) async {
        if (error.response?.statusCode == 401) {
          // Token expired or invalid
          await _tokenStorage.clearAll();
          // You can add a stream to notify about logout
        }
        return handler.next(error);
      },
    ));

    // Add logging interceptor in debug mode
    if (kDebugMode) {
      _dio.interceptors.add(LogInterceptor(
        requestBody: true,
        responseBody: true,
        error: true,
        requestHeader: true,
      ));
    }
  }

  Dio get dio => _dio;

  Future<void> setAuthToken(String token) async {
    await _tokenStorage.saveToken(token);
    await _tokenStorage.saveTokenExpiry();
  }

  Future<void> clearAuth() async {
    await _tokenStorage.clearAll();
  }
}