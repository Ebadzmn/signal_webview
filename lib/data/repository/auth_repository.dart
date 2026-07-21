import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'dart:convert';
import 'package:signal_webview/services/api_service.dart';

class AuthRepository {
  final ApiService _apiService = Get.find<ApiService>();

  Map<String, dynamic> _parseResponse(dynamic data) {
    if (data is String) {
      try {
        return jsonDecode(data);
      } catch (e) {
        return {};
      }
    } else if (data is Map<String, dynamic>) {
      return data;
    }
    return {};
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await _apiService.dio.post(
        '/password_auth.php?action=login',
        data: {
          'email': email,
          'password': password,
        },
      );
      return _parseResponse(response.data);
    } on DioException catch (e) {
      _handleDioError(e);
      throw Exception('An unknown error occurred');
    }
  }

  Future<Map<String, dynamic>> checkSession() async {
    try {
      final response = await _apiService.dio.get('/auth.php?action=whoami');
      return _parseResponse(response.data);
    } on DioException catch (e) {
       _handleDioError(e);
       throw Exception('An unknown error occurred');
    }
  }

  Future<void> logout() async {
    try {
      await _apiService.dio.post('/password_auth.php?action=logout');
    } catch (e) {
      // ignore
    }
  }

  void _handleDioError(DioException e) {
    if (e.response != null) {
      if (e.response!.statusCode == 500) {
         throw Exception('Internal Server Error (500)');
      }
      throw Exception('Server Error: ${e.response!.statusCode}');
    } else if (e.type == DioExceptionType.connectionTimeout || e.type == DioExceptionType.receiveTimeout) {
      throw Exception('Connection Timeout');
    } else {
      throw Exception('Network Error');
    }
  }
}
