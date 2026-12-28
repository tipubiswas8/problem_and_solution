// lib/models/api_response.dart

/// Backend success response structure
class ApiSuccessResponse<T> {
  final bool success;
  final int code;
  final String message;
  final T? data;
  final Map<String, dynamic>? meta;

  ApiSuccessResponse({
    required this.success,
    required this.code,
    required this.message,
    this.data,
    this.meta,
  });

  factory ApiSuccessResponse.fromJson(
      Map<String, dynamic> json,
      T Function(dynamic) fromJsonT,
      ) {
    return ApiSuccessResponse<T>(
      success: json['success'] ?? true,
      code: json['code'] ?? 200,
      message: json['message'] ?? 'Request processed successfully',
      data: json['data'] != null ? fromJsonT(json['data']) : null,
      meta: json['meta'] ?? {'timestamp': DateTime.now().toIso8601String()},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'code': code,
      'message': message,
      'data': data,
      'meta': meta,
    };
  }
}

/// Backend error response structure
class ApiErrorResponse {
  final bool success;
  final int code;
  final String message;
  final Map<String, dynamic>? errors;
  final Map<String, dynamic>? meta;

  ApiErrorResponse({
    required this.success,
    required this.code,
    required this.message,
    this.errors,
    this.meta,
  });

  factory ApiErrorResponse.fromJson(Map<String, dynamic> json) {
    return ApiErrorResponse(
      success: json['success'] ?? false,
      code: json['code'] ?? 500,
      message: json['message'] ?? 'An error occurred.',
      errors: json['errors'],
      meta: json['meta'] ?? {'timestamp': DateTime.now().toIso8601String()},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'code': code,
      'message': message,
      'errors': errors,
      'meta': meta,
    };
  }
}

/// Union type for any backend response
sealed class ApiResponse<T> {
  const ApiResponse();
}

class ApiSuccess<T> extends ApiResponse<T> {
  final ApiSuccessResponse<T> data;

  const ApiSuccess(this.data);
}

class ApiError<T> extends ApiResponse<T> {
  final ApiErrorResponse error;

  const ApiError(this.error);
}