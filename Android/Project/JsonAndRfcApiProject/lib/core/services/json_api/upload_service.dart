// lib/services/upload_service.dart

import 'dart:io';
import 'package:dio/dio.dart';
import '../../../features/auth/data/models/user_for_json_api.dart';
import '../../utils/json_utils/api_utils.dart';
import 'service_locator.dart';

class UploadService {
  final _apiClient = locator.apiClient;

  /// ✅ 6. UPLOAD – Simple file upload
  Future<FileUploadResponse?> uploadFile(File file, String endpoint) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(file.path),
    });

    final response = await _apiClient.upload<FileUploadResponse>(
      endpoint,
      formData,
      fromJsonT: (data) => FileUploadResponse.fromJson(data),
    );

    if (ApiUtils.isSuccess(response)) {
      final uploaded = ApiUtils.getData(response);
      print('✅ File uploaded: ${uploaded?.url}');
      return uploaded;
    } else {
      print('❌ Upload failed: ${ApiUtils.getErrorMessage(response)}');
      return null;
    }
  }

  /// ✅ 7. UPLOAD WITH PROGRESS – File upload with progress tracking
  Future<FileUploadResponse?> uploadFileWithProgress({
    required File file,
    required String endpoint,
    required void Function(int percent) onProgress,
  }) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(file.path),
    });

    final response = await _apiClient.uploadWithProgress<FileUploadResponse>(
      endpoint,
      formData,
      onSendProgress: (sent, total) {
        final percent = (sent / total * 100).round();
        onProgress(percent);
      },
      fromJsonT: (data) => FileUploadResponse.fromJson(data),
    );

    if (ApiUtils.isSuccess(response)) {
      final uploaded = ApiUtils.getData(response);
      print('✅ File uploaded with progress: ${uploaded?.url}');
      return uploaded;
    } else {
      print('❌ Upload failed: ${ApiUtils.getErrorMessage(response)}');
      return null;
    }
  }
}