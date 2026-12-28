// lib/services/service_locator.dart

import 'package:dio/dio.dart';
import 'api_client.dart';
import 'api_config.dart';

class ServiceLocator {
  static final ServiceLocator _instance = ServiceLocator._internal();
  factory ServiceLocator() => _instance;
  ServiceLocator._internal();

  late final ApiClient apiClient;

  void initialize() {
    final dio = Dio();
    final config = ApiConfig(
      baseUrl: 'https://erp.atilimited.net/rfc_api', // Replace with your actual URL
    );

    apiClient = ApiClient(dio: dio, config: config);
  }
}

// Global access
final locator = ServiceLocator();