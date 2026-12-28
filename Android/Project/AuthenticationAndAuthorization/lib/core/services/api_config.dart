// lib/core/services/api_config.dart

import 'package:dio/dio.dart';

class ApiConfig {
  static const String baseUrl = 'http://127.0.0.1:8000/api'; // Replace with your URL

  static BaseOptions get baseOptions => BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 30),
    sendTimeout: const Duration(seconds: 30),
    headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    },
  );

  // API Endpoints
  static const String login = '/sa/authenticate';
  static const String me = '/sa/me';
  static const String logout = '/sa/logout';
  static const String users = '/sa/users';
}