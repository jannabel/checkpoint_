import 'package:employee_checkpoint/core/models/custom_response.dart';
import 'package:employee_checkpoint/core/services/api_service.dart';
import 'package:employee_checkpoint/features/employee/domain/repositories/employee_repository.dart';
import 'package:employee_checkpoint/shared/models/employee.dart';
import 'package:employee_checkpoint/shared/models/employee_punch.dart';
import 'package:logger/logger.dart';

class EmployeeRepository implements IEmployeeRepository {
  final EmployeeApiService _apiService = EmployeeApiService();
  final _logger = Logger();

  @override
  Future<EmployeeModel?> getEmployeeById(String token) async {
    _apiService.dio.options.headers['Authorization'] = 'Bearer $token';

    final response = await _apiService.get('/employees/one');
    if (response.statusCode == 200) {
      return EmployeeModel.fromJson(response.data["data"]);
    } else {
      _logger.e('Failed to fetch employee: ${response.statusMessage}');
      return null;
    }
    // } catch (e, st) {
    //   _logger.e('Error getting employee by ID', error: e, stackTrace: st);
    //   rethrow;
    // }
  }

  @override
  Future<CustomResponse<EmployeeModel>> logEntry(
      {required EmployeeLogs punch, required String token}) async {
    // try {r
    _apiService.dio.options.headers.clear();
    _apiService.dio.options.headers['Authorization'] = 'Bearer $token';
    final response =
        await _apiService.post('/employees/log', data: punch.toJson());
    if (response.statusCode! > 200 && response.statusCode! < 300) {
      var log = EmployeeLogs.fromJson(response.data["data"]["log"]);
      return CustomResponse(
          data: log.employee, success: true, message: 'Log entry successful');
    } else {
      _logger.e('Failed to log employee entry: ${response.statusMessage}');
      return CustomResponse(
        success: false,
        message: 'Failed to log employee entry',
        data: null,
      );
    }
    // } catch (e, st) {
    //   _logger.e('Error logging employee entry', error: e, stackTrace: st);
    //   return CustomResponse(
    //     success: false,
    //     message: 'Error logging employee entry',
    //     data: null,
    //   );
    //   rethrow;
    // }
  }

  @override
  Future<List<EmployeeLogs>> getEmployeeLogs(EmployeeModel employee) async {
    // // try {
    // _apiService.dio.options.headers.clear();
    // final response = await _apiService.get('/employees/logs/${employee.id}');
    // if (response.statusCode == 200) {
    //   final List<dynamic> data = response.data['data'];
    //   return data.map((json) => EmployeeLogs.fromJson(json)).toList();
    // } else {
    //   _logger.e('Failed to fetch employee logs: ${response.statusMessage}');
    //   return [];
    // }
    // // } catch (e, st) {
    // //   _logger.e('Error fetching employee logs', error: e, stackTrace: st);
    return [];
    // // }
  }

  Future<List<EmployeeModel>> getAllHostEmployees() async {
    // try {
    _apiService.dio.options.headers.clear();
    final response = await _apiService.get('visitors/employees');
    var data = response.data;
    final List<dynamic> list = data['data'];

    return list.map((json) => EmployeeModel.fromJson(json)).toList();
    // } catch (e) {
    //   throw Exception('Failed to fetch visit types: $e');
    // }
  }
}
