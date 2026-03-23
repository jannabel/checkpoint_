import 'package:employee_checkpoint/features/visitors/data/nda_repository.dart';

class PdfImageResponse {
  final bool success;
  final String message;
  final PdfImageData data;

  PdfImageResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory PdfImageResponse.fromJson(Map<String, dynamic> json) {
    return PdfImageResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: PdfImageData.fromJson(json['data']),
    );
  }
}

class PdfImageData {
  final List<String> imagePaths;
  final int count;

  PdfImageData({
    required this.imagePaths,
    required this.count,
  });

  factory PdfImageData.fromJson(Map<String, dynamic> json) {
    return PdfImageData(
      imagePaths: List<String>.from(json['imagePaths'] ?? []),
      count: json['count'] ?? 0,
    );
  }
}
