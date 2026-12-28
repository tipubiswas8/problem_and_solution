// lib/services/api_client.dart

import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../features/auth/data/models/json_model/api_response.dart';
import 'api_config.dart';

/// Core API client to handle requests
class ApiClient {
  final Dio _dio;
  final ApiConfig _config;

  ApiClient({
    required Dio dio,
    required ApiConfig config,
  }) : _dio = dio,
        _config = config {
    _setupInterceptors();
  }

  void _setupInterceptors() {
    _dio.options.baseUrl = _config.baseUrl;
    _dio.options.connectTimeout = _config.connectTimeout;
    _dio.options.receiveTimeout = _config.receiveTimeout;
    _dio.options.sendTimeout = _config.sendTimeout;
    _dio.options.headers.addAll(_config.defaultHeaders);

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

  /// Handles successful responses
  ApiSuccess<T> _handleSuccess<T>(
      Response<dynamic> response,
      T Function(dynamic) fromJsonT,
      ) {
    final backend = response.data as Map<String, dynamic>? ?? {};

    return ApiSuccess(
      ApiSuccessResponse<T>.fromJson(backend, fromJsonT),
    );
  }

  /// Handles error responses consistently
  ApiError<T> _handleError<T>(dynamic error) {
    if (!(error is DioException)) {
      return ApiError(
        ApiErrorResponse(
          success: false,
          code: 500,
          message: 'An unexpected error occurred.',
          errors: {'message': 'Unknown client-side error.'},
          meta: {'timestamp': DateTime.now().toIso8601String()},
        ),
      );
    }

    // No response (network, timeout, etc.)
    if (error.response == null) {
      return ApiError(
        ApiErrorResponse(
          success: false,
          code: 503,
          message: 'Network error - please check your connection.',
          errors: {'message': 'No response from server.'},
          meta: {'timestamp': DateTime.now().toIso8601String()},
        ),
      );
    }

    // Normalize backend-provided response
    final backend = error.response?.data as Map<String, dynamic>? ?? {};

    return ApiError(
      ApiErrorResponse(
        success: backend['success'] ?? false,
        code: backend['code'] ?? error.response?.statusCode ?? 500,
        message: backend['message'] ?? 'An error occurred.',
        errors: backend['errors'] ?? {
          'message': backend['message'] ?? 'An unknown server error occurred.',
        },
        meta: backend['meta'] ?? {
          'timestamp': DateTime.now().toIso8601String(),
        },
      ),
    );
  }

  /// Unified request wrapper
  Future<ApiResponse<T>> _request<T>(
      String method,
      String url, {
        dynamic data,
        Map<String, dynamic>? queryParameters,
        Options? options,
        ProgressCallback? onSendProgress,
        ProgressCallback? onReceiveProgress,
        CancelToken? cancelToken,
        required T Function(dynamic) fromJsonT,
      }) async {
    try {
      final response = await _dio.request(
        url,
        options: Options(
          method: method,
          headers: options?.headers,
          sendTimeout: options?.sendTimeout,
          receiveTimeout: options?.receiveTimeout,
        ),
        data: data,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      );

      return _handleSuccess(response, fromJsonT);
    } catch (error) {
      return _handleError(error);
    }
  }

  // ---------- CRUD METHODS ----------

  Future<ApiResponse<T>> get<T>(
      String url, {
        Map<String, dynamic>? queryParameters,
        Options? options,
        CancelToken? cancelToken,
        required T Function(dynamic) fromJsonT,
      }) {
    return _request<T>(
      'GET',
      url,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
      fromJsonT: fromJsonT,
    );
  }

  Future<ApiResponse<T>> post<T>(
      String url, {
        dynamic data,
        Map<String, dynamic>? queryParameters,
        Options? options,
        CancelToken? cancelToken,
        required T Function(dynamic) fromJsonT,
      }) {
    return _request<T>(
      'POST',
      url,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
      fromJsonT: fromJsonT,
    );
  }

  Future<ApiResponse<T>> put<T>(
      String url, {
        dynamic data,
        Map<String, dynamic>? queryParameters,
        Options? options,
        CancelToken? cancelToken,
        required T Function(dynamic) fromJsonT,
      }) {
    return _request<T>(
      'PUT',
      url,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
      fromJsonT: fromJsonT,
    );
  }

  Future<ApiResponse<T>> patch<T>(
      String url, {
        dynamic data,
        Map<String, dynamic>? queryParameters,
        Options? options,
        CancelToken? cancelToken,
        required T Function(dynamic) fromJsonT,
      }) {
    return _request<T>(
      'PATCH',
      url,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
      fromJsonT: fromJsonT,
    );
  }

  Future<ApiResponse<T>> delete<T>(
      String url, {
        dynamic data,
        Map<String, dynamic>? queryParameters,
        Options? options,
        CancelToken? cancelToken,
        required T Function(dynamic) fromJsonT,
      }) {
    return _request<T>(
      'DELETE',
      url,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
      fromJsonT: fromJsonT,
    );
  }

  // ---------- FILE UPLOADS ----------

  Future<ApiResponse<T>> upload<T>(
      String url,
      FormData formData, {
        Map<String, dynamic>? queryParameters,
        Options? options,
        CancelToken? cancelToken,
        required T Function(dynamic) fromJsonT,
      }) {
    return _request<T>(
      'POST',
      url,
      data: formData,
      queryParameters: queryParameters,
      options: Options(
        headers: {
          'Content-Type': 'multipart/form-data',
          ...?options?.headers,
        },
        sendTimeout: options?.sendTimeout,
        receiveTimeout: options?.receiveTimeout,
      ),
      cancelToken: cancelToken,
      fromJsonT: fromJsonT,
    );
  }

  Future<ApiResponse<T>> uploadWithProgress<T>(
      String url,
      FormData formData, {
        required ProgressCallback onSendProgress,
        Map<String, dynamic>? queryParameters,
        Options? options,
        CancelToken? cancelToken,
        required T Function(dynamic) fromJsonT,
      }) {
    return _request<T>(
      'POST',
      url,
      data: formData,
      queryParameters: queryParameters,
      options: Options(
        headers: {
          'Content-Type': 'multipart/form-data',
          ...?options?.headers,
        },
        sendTimeout: options?.sendTimeout,
        receiveTimeout: options?.receiveTimeout,
      ),
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      fromJsonT: fromJsonT,
    );
  }
}