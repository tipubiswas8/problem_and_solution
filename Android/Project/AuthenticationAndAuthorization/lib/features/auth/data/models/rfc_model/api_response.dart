
/// RFC 7807 Problem Details Object (for errors only)
class ProblemDetails {
  final String type;
  final String title;
  final int status;
  final String? detail;
  final String? instance;
  final Map<String, dynamic>? meta;
  final Map<String, List<String>>? errors;

  ProblemDetails({
    required this.type,
    required this.title,
    required this.status,
    this.detail,
    this.instance,
    this.meta,
    this.errors,
  });

  factory ProblemDetails.fromJson(Map<String, dynamic> json) {
    return ProblemDetails(
      type: json['type'] ?? '',
      title: json['title'] ?? '',
      status: json['status'] ?? 0,
      detail: json['detail'],
      instance: json['instance'],
      meta: json['meta'],
      errors: json['errors'] != null
          ? (json['errors'] as Map<String, dynamic>).map(
            (key, value) => MapEntry(
          key,
          List<String>.from(value),
        ),
      )
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'title': title,
      'status': status,
      'detail': detail,
      'instance': instance,
      'meta': meta,
      'errors': errors,
    };
  }
}

/// Backend success response format (NOT RFC 7807)
class ApiSuccessResponse<T> {
  final bool success;
  final String message;
  final T? data;
  final dynamic meta;
  final dynamic links;
  final String timestamp;
  final Map<String, dynamic> extra;

  ApiSuccessResponse({
    required this.success,
    required this.message,
    this.data,
    this.meta,
    this.links,
    required this.timestamp,
    this.extra = const {},
  });

  factory ApiSuccessResponse.fromJson(
      Map<String, dynamic> json,
      T Function(dynamic) fromJsonT,
      ) {
    final extra = Map<String, dynamic>.from(json);
    extra.removeWhere((key, value) =>
        ['success', 'message', 'data', 'meta', 'links', 'timestamp']
            .contains(key));

    return ApiSuccessResponse<T>(
      success: json['success'] ?? true,
      message: json['message'] ?? 'Request processed successfully',
      data: json['data'] != null ? fromJsonT(json['data']) : null,
      meta: json['meta'],
      links: json['links'],
      timestamp: json['timestamp'] ?? DateTime.now().toIso8601String(),
      extra: extra,
    );
  }
}

/// Backend error response format (RFC 7807 compliant with extensions)
class ApiErrorResponse extends ProblemDetails {
  ApiErrorResponse({
    required super.type,
    required super.title,
    required super.status,
    super.detail,
    super.instance,
    super.meta,
    super.errors,
  });

  factory ApiErrorResponse.fromJson(Map<String, dynamic> json) {
    return ApiErrorResponse(
      type: json['type'] ?? 'https://erp.atilimited.net/errors/internal-server-error',
      title: json['title'] ?? 'Internal Server Error',
      status: json['status'] ?? 500,
      detail: json['detail'],
      instance: json['instance'],
      meta: json['meta'],
      errors: json['errors'] != null
          ? (json['errors'] as Map<String, dynamic>).map(
            (key, value) => MapEntry(
          key,
          List<String>.from(value),
        ),
      )
          : null,
    );
  }
}

/// Common API response union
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