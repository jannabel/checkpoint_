import 'package:employee_checkpoint/core/services/api_service.dart';
import 'package:employee_checkpoint/shared/models/pdf_model.dart';
import 'package:employee_checkpoint/shared/models/visitor_model.dart';

class NDARepository {
  final ApiService _apiService = ApiService();

  Future<NDAModel> getNDA(VisitorModel model) async {
    return await _apiService
        .postPdf('nda/pdf', data: model.toJsonNDA())
        .then((response) {
      if (response.statusCode! >= 200 && response.statusCode! < 300) {
        return NDAModel(
            id: response.data['data']['ndaId'],
            urls: PdfImageResponse.fromJson(response.data).data.imagePaths);
      } else {
        throw Exception('Failed to load NDA');
      }
    }).catchError((error) {
      throw Exception('Failed to load NDA: $error');
    });
  }
}

class NDAModel {
  final String id;
  List<String>? urls;

  NDAModel({required this.id, this.urls});

  factory NDAModel.fromJson(Map<String, dynamic> json) {
    return NDAModel(
      id: json['ndaId'] as String,
      urls: List<String>.from(json['urls'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'urls': urls,
    };
  }
}
