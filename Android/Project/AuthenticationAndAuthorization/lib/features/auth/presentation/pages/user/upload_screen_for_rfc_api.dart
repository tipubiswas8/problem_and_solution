
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../../../../../core/services/rfc_api/upload_service.dart';

class UploadScreen extends StatefulWidget {
  @override
  _UploadScreenState createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  final _uploadService = UploadService();
  double _progress = 0.0;
  bool _isUploading = false;
  String? _uploadedUrl;

  Future<void> _pickAndUpload() async {
    final result = await FilePicker.platform.pickFiles();
    if (result == null) return;

    final file = File(result.files.single.path!);
    setState(() {
      _isUploading = true;
      _progress = 0.0;
    });

    final uploaded = await _uploadService.uploadDocument(
      file,
      onProgress: (percent) {
        setState(() {
          _progress = percent / 100;
        });
      },
    );

    setState(() {
      _isUploading = false;
      if (uploaded != null) {
        _uploadedUrl = uploaded.url;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Upload successful!')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Upload failed!'), backgroundColor: Colors.red),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Upload Document')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_isUploading) ...[
              LinearProgressIndicator(value: _progress),
              const SizedBox(height: 16),
              Text('${(_progress * 100).toStringAsFixed(0)}%'),
            ] else if (_uploadedUrl != null) ...[
              const Icon(Icons.check_circle, color: Colors.green, size: 48),
              const SizedBox(height: 16),
              Text('Uploaded: $_uploadedUrl'),
            ],
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isUploading ? null : _pickAndUpload,
              child: const Text('Select and Upload File'),
            ),
          ],
        ),
      ),
    );
  }
}