// lib/models/user_for_rfc_api.dart

class User {
  final int id;
  final String name;
  final String email;

  User({
    required this.id,
    required this.name,
    required this.email,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      email: json['email'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
    };
  }
}

class FileUploadResponse {
  final String id;
  final String url;
  final String filename;
  final int size;
  final String mimeType;

  FileUploadResponse({
    required this.id,
    required this.url,
    required this.filename,
    required this.size,
    required this.mimeType,
  });

  factory FileUploadResponse.fromJson(Map<String, dynamic> json) {
    return FileUploadResponse(
      id: json['id'],
      url: json['url'],
      filename: json['filename'],
      size: json['size'],
      mimeType: json['mimeType'],
    );
  }
}