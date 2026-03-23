import 'package:employee_checkpoint/core/models/custom_response.dart';
import 'package:employee_checkpoint/core/services/api_service.dart';
import 'package:employee_checkpoint/features/employee/domain/repositories/employee_repository.dart';
import 'package:employee_checkpoint/shared/models/employee.dart';
import 'package:employee_checkpoint/shared/models/employee_punch.dart';
import 'package:logger/logger.dart';
import 'package:dio/dio.dart';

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
  Future<EmployeeStatus> getCurrentStatus(String employeeId) async {
    final response = await _apiService.get('/employees/$employeeId/status');
    return EmployeeStatus.fromJson(response.data['data']);
  }

  @override
  Future<CustomResponse<void>> logEntry({
    required String employeeId,
    required String logType, // 'IN' or 'OUT'
  }) async {
    try {
      final response = await _apiService.post('/employees/log-user', data: {
        'employeeId': employeeId,
        'logType': logType,
      });

      // Handle validation errors (400)
      if (response.statusCode! >= 300) {
        final errorData = response.data;
        String errorMessage = _getValidationErrorMessage(
          errorData["message"] as String? ?? 'Error de validación',
          logType,
        );
        return CustomResponse(
          success: false,
          message: errorMessage,
        );
      }

      // Handle successful response
      if (response.statusCode! > 200 && response.statusCode! < 300) {
        return CustomResponse(
          success: true,
          message: _getSuccessMessage(logType),
        );
      }

      // Handle other errors
      _logger.e('Failed to log entry: ${response.statusMessage}');
      return CustomResponse(
        success: false,
        message: 'Error al registrar entrada',
      );
    } on DioException catch (e) {
      _logger.e('Dio error logging entry', error: e);

      // Handle Dio specific errors
      if (e.response != null && e.response!.data != null) {
        // If we have a response with data, use the API's error message
        final errorData = e.response!.data;
        String errorMessage = _getValidationErrorMessage(
          errorData["message"] as String? ?? 'Error de conexión',
          logType,
        );
        return CustomResponse(
          success: false,
          message: errorMessage,
        );
      }

      // Handle connection/timeout errors
      return CustomResponse(
        success: false,
        message: _getDioErrorMessage(e),
      );
    } catch (e, st) {
      _logger.e('Error logging entry', error: e, stackTrace: st);
      return CustomResponse(
        success: false,
        message: 'Error inesperado',
      );
    }
  }

  String _getValidationErrorMessage(String apiMessage, String logType) {
    // Handle known validation errors
    switch (apiMessage) {
      case "Already have a IN log for today":
        return "Ya registraste tu entrada hoy";
      case "Cannot log OUT without an IN log first":
        return "Debes registrar tu entrada antes de poder salir";
      case "Cannot take a break without clocking in first":
        return "Debes registrar tu entrada antes de tomar un descanso";
      case "Cannot take a break after clocking out":
        return "No puedes tomar un descanso después de registrar tu salida";
      case "Already took a break today":
        return "Ya tomaste tu descanso hoy";
      default:
        // Handle action-specific generic errors
        switch (logType) {
          case "IN":
            return "No se pudo registrar tu entrada";
          case "OUT":
            return "No se pudo registrar tu salida";
          case "BREAK":
            return "No se pudo registrar tu descanso";
          default:
            return "Error al registrar acción";
        }
    }
  }

  String _getDioErrorMessage(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Error de conexión. Por favor, intenta de nuevo.';
      case DioExceptionType.connectionError:
        return 'No hay conexión a internet';
      default:
        return 'Error de conexión';
    }
  }

  String _getSuccessMessage(String logType) {
    switch (logType) {
      case "IN":
        return "¡Entrada registrada exitosamente!";
      case "OUT":
        return "¡Salida registrada exitosamente!";
      case "BREAK":
        return "¡Descanso registrado exitosamente!";
      default:
        return "¡Acción registrada exitosamente!";
    }
  }

  @override
  Future<CustomResponse<void>> handleBreak({
    required String employeeId,
    String? details,
  }) async {
    var response = await _apiService.post('/employees/break-user', data: {
      'employeeId': employeeId,
      'details': details,
    });

    if (response.statusCode! > 200 && response.statusCode! < 300) {
      return CustomResponse(
        success: true,
        message: 'Descanso registrado exitosamente',
      );
    } else {
      return CustomResponse(
        success: false,
        message: 'Error al registrar descanso',
      );
    }
  }

  // @override
  // Future<CustomResponse<EmployeeModel>> logEntry(
  //     {required EmployeeLogs punch, required String token}) async {
  //   // try {r
  //   _apiService.dio.options.headers.clear();
  //   _apiService.dio.options.headers['Authorization'] = 'Bearer $token';
  //   final response =
  //       await _apiService.post('/employees/log', data: punch.toJson());
  //   if (response.statusCode! > 200 && response.statusCode! < 300) {
  //     var log = EmployeeLogs.fromJson(response.data["data"]["log"]);
  //     return CustomResponse(
  //         data: log.employee, success: true, message: 'Log entry successful');
  //   } else {
  //     _logger.e('Failed to log employee entry: ${response.statusMessage}');
  //     return CustomResponse(
  //       success: false,
  //       message: 'Failed to log employee entry',
  //       data: null,
  //     );
  //   }
  //   // } catch (e, st) {
  //   //   _logger.e('Error logging employee entry', error: e, stackTrace: st);
  //   //   return CustomResponse(
  //   //     success: false,
  //   //     message: 'Error logging employee entry',
  //   //     data: null,
  //   //   );
  //   //   rethrow;
  //   // }
  // }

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
