// lib/services/api_client.dart

import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../features/auth/data/models/rfc_model/api_response.dart';
import 'api_config.dart';

/// Custom request configuration options (renamed to avoid conflict with Dio's RequestOptions)
class CustomRequestOptions {
  final Map<String, dynamic>? headers;
  final Map<String, dynamic>? queryParameters;
  final Duration? timeout;
  final CancelToken? cancelToken;
  final ProgressCallback? onSendProgress;
  final ProgressCallback? onReceiveProgress;

  const CustomRequestOptions({
    this.headers,
    this.queryParameters,
    this.timeout,
    this.cancelToken,
    this.onSendProgress,
    this.onReceiveProgress,
  });

  // Helper method to merge with another CustomRequestOptions
  CustomRequestOptions copyWith({
    Map<String, dynamic>? headers,
    Map<String, dynamic>? queryParameters,
    Duration? timeout,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) {
    return CustomRequestOptions(
      headers: headers ?? this.headers,
      queryParameters: queryParameters ?? this.queryParameters,
      timeout: timeout ?? this.timeout,
      cancelToken: cancelToken ?? this.cancelToken,
      onSendProgress: onSendProgress ?? this.onSendProgress,
      onReceiveProgress: onReceiveProgress ?? this.onReceiveProgress,
    );
  }
}

/// Core API Client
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

    if (kDebugMode) {
      _dio.interceptors.add(LogInterceptor(
        requestBody: true,
        responseBody: true,
        error: true,
      ));
    }
  }

  /// Handles successful API responses
  ApiSuccess<T> _handleSuccess<T>(
      Response<dynamic> response,
      T Function(dynamic) fromJsonT,
      ) {
    return ApiSuccess(
      ApiSuccessResponse<T>.fromJson(response.data, fromJsonT),
    );
  }

  /// Handles API errors consistently (RFC 7807)
  ApiError<T> _handleError<T>(dynamic error) {
    if (error is DioException) {
      // No response (network / timeout)
      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.sendTimeout) {
        return ApiError(
          ApiErrorResponse(
            type: 'https://erp.atilimited.net/errors/timeout-error',
            title: 'Timeout Error',
            status: 408,
            detail: 'Request timeout - please try again',
            meta: {'timestamp': DateTime.now().toIso8601String()},
          ),
        );
      }

      if (error.type == DioExceptionType.connectionError ||
          error.type == DioExceptionType.unknown) {
        return ApiError(
          ApiErrorResponse(
            type: 'https://erp.atilimited.net/errors/network-error',
            title: 'Network Error',
            status: 503,
            detail: 'Network error - please check your connection',
            meta: {'timestamp': DateTime.now().toIso8601String()},
          ),
        );
      }

      // Parse backend RFC 7807 response
      if (error.response != null && error.response!.data != null) {
        try {
          final errorData = error.response!.data as Map<String, dynamic>;
          return ApiError(
            ApiErrorResponse.fromJson(errorData),
          );
        } catch (e) {
          return ApiError(
            ApiErrorResponse(
              type: 'https://erp.atilimited.net/errors/generic-${error.response?.statusCode ?? 500}',
              title: 'Error',
              status: error.response?.statusCode ?? 500,
              detail: error.message,
              meta: {'timestamp': DateTime.now().toIso8601String()},
            ),
          );
        }
      }

      return ApiError(
        ApiErrorResponse(
          type: 'https://erp.atilimited.net/errors/unknown-error',
          title: 'Unknown Error',
          status: 500,
          detail: error.message ?? 'An unexpected error occurred',
          meta: {'timestamp': DateTime.now().toIso8601String()},
        ),
      );
    }

    return ApiError(
      ApiErrorResponse(
        type: 'https://erp.atilimited.net/errors/internal-server-error',
        title: 'Internal Server Error',
        status: 500,
        detail: 'An unexpected error occurred',
        meta: {'timestamp': DateTime.now().toIso8601String()},
      ),
    );
  }

  /// Core request handler
  Future<ApiResponse<T>> _request<T>(
      String method,
      String url, {
        dynamic data,
        Map<String, dynamic>? queryParameters,
        CustomRequestOptions? options,
        required T Function(dynamic) fromJsonT,
      }) async {
    try {
      final response = await _dio.request(
        url,
        options: Options(
          method: method,
          headers: options?.headers,
          sendTimeout: options?.timeout,
          receiveTimeout: options?.timeout,
        ),
        data: data,
        queryParameters: queryParameters,
        cancelToken: options?.cancelToken,
        onSendProgress: options?.onSendProgress,
        onReceiveProgress: options?.onReceiveProgress,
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
        CustomRequestOptions? options,
        required T Function(dynamic) fromJsonT,
      }) {
    return _request<T>(
      'GET',
      url,
      queryParameters: queryParameters,
      options: options,
      fromJsonT: fromJsonT,
    );
  }

  Future<ApiResponse<T>> post<T>(
      String url, {
        dynamic data,
        Map<String, dynamic>? queryParameters,
        CustomRequestOptions? options,
        required T Function(dynamic) fromJsonT,
      }) {
    return _request<T>(
      'POST',
      url,
      data: data,
      queryParameters: queryParameters,
      options: options,
      fromJsonT: fromJsonT,
    );
  }

  Future<ApiResponse<T>> patch<T>(
      String url, {
        dynamic data,
        Map<String, dynamic>? queryParameters,
        CustomRequestOptions? options,
        required T Function(dynamic) fromJsonT,
      }) {
    return _request<T>(
      'PATCH',
      url,
      data: data,
      queryParameters: queryParameters,
      options: options,
      fromJsonT: fromJsonT,
    );
  }

  Future<ApiResponse<T>> put<T>(
      String url, {
        dynamic data,
        Map<String, dynamic>? queryParameters,
        CustomRequestOptions? options,
        required T Function(dynamic) fromJsonT,
      }) {
    return _request<T>(
      'PUT',
      url,
      data: data,
      queryParameters: queryParameters,
      options: options,
      fromJsonT: fromJsonT,
    );
  }

  Future<ApiResponse<T>> delete<T>(
      String url, {
        dynamic data,
        Map<String, dynamic>? queryParameters,
        CustomRequestOptions? options,
        required T Function(dynamic) fromJsonT,
      }) {
    return _request<T>(
      'DELETE',
      url,
      data: data,
      queryParameters: queryParameters,
      options: options,
      fromJsonT: fromJsonT,
    );
  }

  // ---------- FILE UPLOADS ----------

  Future<ApiResponse<T>> upload<T>(
      String url,
      FormData formData, {
        Map<String, dynamic>? queryParameters,
        CustomRequestOptions? options,
        required T Function(dynamic) fromJsonT,
      }) {
    return _request<T>(
      'POST',
      url,
      data: formData,
      queryParameters: queryParameters,
      options: options?.copyWith(
        headers: {
          'Content-Type': 'multipart/form-data',
          ...?options?.headers,
        },
      ),
      fromJsonT: fromJsonT,
    );
  }

  Future<ApiResponse<T>> uploadWithProgress<T>(
      String url,
      FormData formData, {
        required ProgressCallback onSendProgress,
        Map<String, dynamic>? queryParameters,
        CustomRequestOptions? options,
        required T Function(dynamic) fromJsonT,
      }) {
    return _request<T>(
      'POST',
      url,
      data: formData,
      queryParameters: queryParameters,
      options: options?.copyWith(
        headers: {
          'Content-Type': 'multipart/form-data',
          ...?options?.headers,
        },
        onSendProgress: onSendProgress,
      ),
      fromJsonT: fromJsonT,
    );
  }
}