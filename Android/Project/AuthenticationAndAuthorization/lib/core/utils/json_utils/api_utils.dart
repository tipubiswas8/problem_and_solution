// lib/utils/api_utils.dart

import '../../../features/auth/data/models/json_model/api_response.dart';

/// Frontend Utility Helpers
class ApiUtils {
  // ---------- Response Type Checkers ----------

  /// Check if response is successful
  static bool isSuccess<T>(ApiResponse<T> response) {
    return response is ApiSuccess<T>;
  }

  /// Check if response is an error
  static bool isError<T>(ApiResponse<T> response) {
    return response is ApiError<T>;
  }

  // ---------- Common Extractors ----------

  /// Get response code
  static int getCode<T>(ApiResponse<T> response) {
    if (response is ApiSuccess<T>) {
      return response.data.code;
    } else if (response is ApiError<T>) {
      return response.error.code;
    }
    return 0;
  }

  /// Get response message
  static String getMessage<T>(ApiResponse<T> response) {
    if (response is ApiSuccess<T>) {
      return response.data.message;
    } else if (response is ApiError<T>) {
      return response.error.message;
    }
    return '';
  }

  /// Get meta data
  static Map<String, dynamic>? getMeta<T>(ApiResponse<T> response) {
    if (response is ApiSuccess<T>) {
      return response.data.meta;
    } else if (response is ApiError<T>) {
      return response.error.meta;
    }
    return null;
  }

  /// Get timestamp
  static String getTimestamp<T>(ApiResponse<T> response) {
    final meta = getMeta(response);
    return meta?['timestamp'] ?? DateTime.now().toIso8601String();
  }

  /// Get success data
  static T? getData<T>(ApiResponse<T> response) {
    if (response is ApiSuccess<T>) {
      return response.data.data;
    }
    return null;
  }

  // ---------- Error Helpers ----------

  /// Check if response has any errors
  static bool hasError<T>(ApiResponse<T> response) {
    if (response is ApiError<T>) {
      return response.error.errors != null && response.error.errors!.isNotEmpty;
    }
    return false;
  }

  /// Get error message (user-friendly)
  static String getErrorMessage<T>(ApiResponse<T> response) {
    if (response is! ApiError<T>) return '';

    final errors = response.error.errors;
    if (errors != null) {
      return errors['message'] ?? response.error.message;
    }
    return response.error.message;
  }

  /// Get first error message (useful for quick notifications)
  static String getFirstError<T>(ApiResponse<T> response) {
    if (response is! ApiError<T>) return '';

    final errors = response.error.errors ?? {};
    if (errors.isEmpty) return '';

    final firstKey = errors.keys.first;
    final firstValue = errors[firstKey];

    if (firstValue is List) {
      return firstValue.isNotEmpty ? firstValue[0].toString() : '';
    }
    return firstValue.toString();
  }

  /// Get all errors
  static Map<String, dynamic> getAllErrors<T>(ApiResponse<T> response) {
    if (response is ApiError<T>) {
      return response.error.errors ?? {};
    }
    return {};
  }

  // ---------- Validation Helpers ----------

  /// Check if response has validation errors (422)
  static bool hasValidationErrors<T>(ApiResponse<T> response) {
    if (response is ApiError<T>) {
      return response.error.code == 422;
    }
    return false;
  }

  /// Get validation errors (field-specific)
  static Map<String, List<String>> getValidationErrors<T>(
      ApiResponse<T> response,
      ) {
    if (!hasValidationErrors(response)) {
      return {};
    }

    final errors = (response as ApiError<T>).error.errors;
    if (errors == null) return {};

    // Handle both formats: { field: "message" } or { field: ["message1", "message2"] }
    final result = <String, List<String>>{};
    errors.forEach((key, value) {
      if (value is List) {
        result[key] = List<String>.from(value);
      } else if (value is String) {
        result[key] = [value];
      } else if (value is Map) {
        // Handle nested error structures if needed
        result[key] = [value.toString()];
      }
    });

    return result;
  }

  // ---------- Convenience Methods ----------

  /// Get response data with type safety
  static T? getDataOrNull<T>(ApiResponse<T> response) {
    return isSuccess(response) ? (response as ApiSuccess<T>).data.data : null;
  }

  /// Check if response is success and has data
  static bool hasData<T>(ApiResponse<T> response) {
    return isSuccess(response) && getData(response) != null;
  }

  /// Extract RFC 7807 compatible problem details (if needed)
  static Map<String, dynamic> getProblemDetails<T>(ApiResponse<T> response) {
    if (response is ApiError<T>) {
      return {
        'type': 'https://erp.atilimited.net/errors/${response.error.code}',
        'title': response.error.message,
        'status': response.error.code,
        'detail': getErrorMessage(response),
        'instance': null,
        'meta': response.error.meta,
      };
    }
    return {};
  }
}