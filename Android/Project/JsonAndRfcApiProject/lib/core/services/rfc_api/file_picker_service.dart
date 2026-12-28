// lib/services/file_picker_service.dart

import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:file_picker/file_picker.dart';

class FilePickerService {
  /// Pick a single file
  static Future<File?> pickFile() async {
    // For web, you might need different handling
    if (kIsWeb) {
      // Web implementation
      final result = await FilePicker.platform.pickFiles();
      if (result != null) {
        return File(result.files.single.path!);
      }
      return null;
    }

    // For mobile (iOS/Android) and desktop
    try {
      final result = await FilePicker.platform.pickFiles();
      if (result != null) {
        return File(result.files.single.path!);
      }
      return null;
    } catch (e) {
      print('Error picking file: $e');
      return null;
    }
  }

  /// Pick multiple files
  static Future<List<File>?> pickMultipleFiles() async {
    try {
      final result = await FilePicker.platform.pickFiles(allowMultiple: true);
      if (result != null) {
        return result.files.map((file) => File(file.path!)).toList();
      }
      return null;
    } catch (e) {
      print('Error picking files: $e');
      return null;
    }
  }

  /// Pick image with specific extensions
  static Future<File?> pickImage() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'gif'],
      );
      if (result != null) {
        return File(result.files.single.path!);
      }
      return null;
    } catch (e) {
      print('Error picking image: $e');
      return null;
    }
  }

  /// Pick custom file types
  static Future<File?> pickCustomFile(List<String> extensions) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: extensions,
      );
      if (result != null) {
        return File(result.files.single.path!);
      }
      return null;
    } catch (e) {
      print('Error picking custom file: $e');
      return null;
    }
  }
}