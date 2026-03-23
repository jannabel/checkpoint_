import 'package:employee_checkpoint/core/models/custom_response.dart';
import 'package:employee_checkpoint/core/models/visit_type.dart';
import 'package:employee_checkpoint/core/services/api_service.dart';
import 'package:employee_checkpoint/features/employee/data/repositories/supabase_employee_repository.dart';
import 'package:employee_checkpoint/shared/models/visitor_model.dart';

class VisitorRepository {
  final ApiService _apiService = ApiService();
  final SupabaseEmployeeRepository _supabaseEmployeeRepository =
      SupabaseEmployeeRepository();

  Future<CustomResponse<String?>> createVisitor(VisitorModel visitor) async {
    var documentUrl1 = await _supabaseEmployeeRepository.uploadDocuments(
      'front_id_photo.png',
      visitor.frontIdPhotoFile!,
      visitor.name,
    );
    var documentUrl2 = await _supabaseEmployeeRepository.uploadDocuments(
      'back_id_photo.png',
      visitor.backIdPhotoFile!,
      visitor.name,
    );
    var signatureImage = await _supabaseEmployeeRepository.uploadDocuments(
      'signature.png',
      visitor.signatureFile!,
      visitor.name,
    );

    var data = visitor.copyWith(
        signatureImage: signatureImage,
        documentUrl1: documentUrl1,
        documentUrl2: documentUrl2);

    return await _apiService
        .post(
      'visitors',
      data: data.toJson(),
    )
        .then((response) {
      if (response.statusCode! < 200 || response.statusCode! >= 300) {
        return CustomResponse(
          data: null,
          statusCode: response.statusCode,
          message: response.statusMessage,
          success: false,
        );
      }
      // Safely extract token as string

      return CustomResponse(
        data: response.data['data']['token'],
        statusCode: response.statusCode,
        message: response.statusMessage,
        success: response.statusCode! >= 200 && response.statusCode! < 300,
      );
    });
  }

  Future<List<VisitType>> getVisitTypes() async {
    try {
      final response = await _apiService.get('visit-type');
      final data = response.data;
      if (response.statusCode! >= 200 && response.statusCode! < 300) {
        final List<dynamic> visitTypesList = data['data'];

        return visitTypesList.map((json) => VisitType.fromJson(json)).toList();
      } else {
        return [];
      }
    } catch (e) {
      throw Exception('Failed to fetch visit types: $e');
    }
  }
}
