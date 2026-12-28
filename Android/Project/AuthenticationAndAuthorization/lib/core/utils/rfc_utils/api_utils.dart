// lib/utils/api_utils.dart

import '../../../features/auth/data/models/rfc_model/api_response.dart';

/// Utility helpers for frontend
class ApiUtils {
  /// Check if response is successful
  static bool isSuccess<T>(ApiResponse<T> response) {
    return response is ApiSuccess<T>;
  }

  /// Check if response is an error
  static bool isError<T>(ApiResponse<T> response) {
    return response is ApiError<T>;
  }

  /// Get error details from response
  static ProblemDetails? getErrorDetails<T>(ApiResponse<T> response) {
    if (response is ApiError<T>) {
      return response.error;
    }
    return null;
  }

  /// Get error type
  static String getErrorType<T>(ApiResponse<T> response) {
    if (response is ApiError<T>) {
      return response.error.type;
    }
    return '';
  }

  /// Get error title
  static String getErrorTitle<T>(ApiResponse<T> response) {
    if (response is ApiError<T>) {
      return response.error.title;
    }
    return '';
  }

  /// Get error status
  static int getErrorStatus<T>(ApiResponse<T> response) {
    if (response is ApiError<T>) {
      return response.error.status;
    }
    return 0;
  }

  /// Get error instance
  static String getErrorInstance<T>(ApiResponse<T> response) {
    if (response is ApiError<T>) {
      return response.error.instance ?? '';
    }
    return '';
  }

  /// Get error detail
  static String getErrorDetail<T>(ApiResponse<T> response) {
    if (response is ApiError<T>) {
      return response.error.detail ?? '';
    }
    return '';
  }

  /// Get error message (user-friendly)
  static String getErrorMessage<T>(ApiResponse<T> response) {
    if (response is ApiError<T>) {
      return response.error.meta?['message'] ??
          response.error.detail ??
          response.error.title ??
          'An unknown error occurred';
    }
    return '';
  }

  /// Get meta data
  static dynamic getMetaData<T>(ApiResponse<T> response) {
    if (response is ApiSuccess<T>) {
      return response.data.meta;
    }
    if (response is ApiError<T>) {
      return response.error.meta;
    }
    return null;
  }

  /// Get meta message
  static String? getMetaMessage<T>(ApiResponse<T> response) {
    final meta = getMetaData(response);
    return meta?['message'] as String?;
  }

  /// Get request ID
  static String? getRequestId<T>(ApiResponse<T> response) {
    final meta = getMetaData(response);
    return meta?['request_id'] as String?;
  }

  /// Check if response has any errors (e.g., validation errors)
  static bool hasError<T>(ApiResponse<T> response) {
    if (response is ApiError<T>) {
      return response.error.errors != null &&
          response.error.errors!.isNotEmpty;
    }
    return false;
  }

  /// Get the first error message (useful for quick user notifications)
  static String? getFirstError<T>(ApiResponse<T> response) {
    if (response is! ApiError<T>) return null;

    // Handle validation errors
    final errors = response.error.errors;
    if (errors != null && errors.isNotEmpty) {
      final firstKey = errors.keys.first;
      final firstMessage = errors[firstKey]?.first;
      return firstMessage;
    }

    // Fallback to general error detail or meta message
    return response.error.detail ??
        response.error.meta?['message'] ??
        response.error.title;
  }

  /// Get all validation errors grouped by field
  static Map<String, List<String>> getAllErrors<T>(ApiResponse<T> response) {
    if (response is ApiError<T> && response.error.errors != null) {
      return response.error.errors!;
    }
    return {};
  }

  /// Check if response has validation errors
  static bool hasValidationErrors<T>(ApiResponse<T> response) {
    return response is ApiError<T> && response.error.status == 422;
  }

  /// Get validation errors grouped by field
  static Map<String, List<String>> getValidationErrors<T>(
      ApiResponse<T> response) {
    if (!hasValidationErrors(response)) {
      return {};
    }
    return (response as ApiError<T>).error.errors ?? {};
  }

  /// Get success data (type-safe)
  static T? getData<T>(ApiResponse<T> response) {
    if (response is ApiSuccess<T>) {
      return response.data.data;
    }
    return null;
  }

  /// Get success message
  static String getSuccessMessage<T>(ApiResponse<T> response) {
    if (response is ApiSuccess<T>) {
      return response.data.message;
    }
    return '';
  }
}