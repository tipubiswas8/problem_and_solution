// lib/services/upload_service.dart

import 'dart:io';
import 'package:dio/dio.dart';
import '../../../features/auth/data/models/user_for_rfc_api.dart';
import '../../utils/rfc_utils/api_utils.dart';
import 'service_locator.dart';

class UploadService {
  final _apiClient = locator.apiClient;

  /// ✅ 6. UPLOAD – Simple file upload
  Future<FileUploadResponse?> uploadAvatar(File file) async {
    final formData = FormData.fromMap({
      'avatar': await MultipartFile.fromFile(file.path),
    });

    final response = await _apiClient.upload<FileUploadResponse>(
      '/upload/avatar',
      formData,
      fromJsonT: (data) => FileUploadResponse.fromJson(data),
    );

    if (ApiUtils.isSuccess(response)) {
      final uploaded = ApiUtils.getData(response);
      print('Avatar uploaded: ${uploaded?.url}');
      return uploaded;
    } else {
      print('Upload failed: ${ApiUtils.getErrorMessage(response)}');
      return null;
    }
  }

  /// ✅ 7. UPLOAD WITH PROGRESS – File upload with progress tracking
  Future<FileUploadResponse?> uploadDocument(
      File file, {
        required void Function(int percent) onProgress,
      }) async {
    final formData = FormData.fromMap({
      'document': await MultipartFile.fromFile(file.path),
    });

    final response = await _apiClient.uploadWithProgress<FileUploadResponse>(
      '/upload/document',
      formData,
      onSendProgress: (sent, total) {
        final percent = (sent / total * 100).round();
        onProgress(percent);
      },
      fromJsonT: (data) => FileUploadResponse.fromJson(data),
    );

    if (ApiUtils.isSuccess(response)) {
      final uploaded = ApiUtils.getData(response);
      print('Document uploaded: ${uploaded?.url}');
      return uploaded;
    } else {
      print('Upload failed: ${ApiUtils.getErrorMessage(response)}');
      return null;
    }
  }
}