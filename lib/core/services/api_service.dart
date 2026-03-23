import 'package:dio/dio.dart';
import 'package:employee_checkpoint/core/config/enviroment.dart';

class ApiService {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: Enviroment.apiUrl,
    receiveDataWhenStatusError: true,
    validateStatus: (status) {
      return status! < 500; // Accept anything less than 500
    },
  ));

  Future<Response> get(String endpoint,
      {Map<String, dynamic>? queryParameters}) async {
    try {
      return await _dio.get(endpoint, queryParameters: queryParameters);
    } catch (e) {
      throw Exception('Failed to load data: $e');
    }
  }

  Future<Response> post(String endpoint, {Map<String, dynamic>? data}) async {
    try {
      return await _dio.post(endpoint, data: data);
    } catch (e) {
      throw Exception('Failed to post data: $e');
    }
  }

  Future<Response> postPdf(String endpoint,
      {Map<String, dynamic>? data}) async {
    try {
      return await _dio.post(endpoint, data: data);
    } catch (e) {
      throw Exception('Failed to post data: $e');
    }
  }

  Future<Response> put(String endpoint, {Map<String, dynamic>? data}) async {
    try {
      return await _dio.put(endpoint, data: data);
    } catch (e) {
      throw Exception('Failed to update data: $e');
    }
  }

  Future<Response> delete(String endpoint, {Map<String, dynamic>? data}) async {
    try {
      return await _dio.delete(endpoint, data: data);
    } catch (e) {
      throw Exception('Failed to delete data: $e');
    }
  }
}

class EmployeeApiService {
  final Dio dio = Dio(BaseOptions(
    baseUrl: Enviroment.apiUrl,
    receiveDataWhenStatusError: true,
    validateStatus: (status) {
      return status! < 500; // Accept anything less than 500
    },
  ));

  Future<Response> get(String endpoint,
      {Map<String, dynamic>? queryParameters}) async {
    try {
      return await dio.get(endpoint, queryParameters: queryParameters);
    } catch (e) {
      throw Exception('Failed to load data: $e');
    }
  }

  Future<Response> post(String endpoint, {Map<String, dynamic>? data}) async {
    try {
      return await dio.post(endpoint, data: data);
    } catch (e) {
      throw Exception('Failed to post data: $e');
    }
  }

  Future<Response> put(String endpoint, {Map<String, dynamic>? data}) async {
    try {
      return await dio.put(endpoint, data: data);
    } catch (e) {
      throw Exception('Failed to update data: $e');
    }
  }

  Future<Response> delete(String endpoint, {Map<String, dynamic>? data}) async {
    try {
      return await dio.delete(endpoint, data: data);
    } catch (e) {
      throw Exception('Failed to delete data: $e');
    }
  }
}
