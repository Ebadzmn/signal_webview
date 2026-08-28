import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:signal_webview/data/models/device_token_request.dart';
import 'package:signal_webview/services/api_service.dart';

abstract class DeviceTokenRemoteDataSource {
  Future<bool> registerDevice(DeviceTokenRequest request);
  Future<bool> unregisterDevice(DeviceTokenRequest request);
}

class DeviceTokenRemoteDataSourceImpl implements DeviceTokenRemoteDataSource {
  final ApiService _apiService;

  DeviceTokenRemoteDataSourceImpl(this._apiService);

  Map<String, dynamic> _parseResponse(dynamic data) {
    if (data is String) {
      try {
        return jsonDecode(data);
      } catch (_) {
        return {};
      }
    } else if (data is Map<String, dynamic>) {
      return data;
    }
    return {};
  }

  @override
  Future<bool> registerDevice(DeviceTokenRequest request) async {
    try {
      final response = await _apiService.dio.post(
        '/register_device.php?action=register',
        data: request.toRegisterJson(),
      );
      final parsed = _parseResponse(response.data);
      return parsed['ok'] == true;
    } on DioException catch (e) {
      _handleDioError(e);
      rethrow;
    }
  }

  @override
  Future<bool> unregisterDevice(DeviceTokenRequest request) async {
    try {
      final response = await _apiService.dio.post(
        '/register_device.php?action=unregister',
        data: request.toUnregisterJson(),
      );
      final parsed = _parseResponse(response.data);
      return parsed['ok'] == true;
    } on DioException catch (e) {
      _handleDioError(e);
      rethrow;
    }
  }

  void _handleDioError(DioException e) {
    if (e.response != null) {
      if (e.response!.statusCode == 401) {
        throw Exception('Unauthenticated request (401)');
      }
      throw Exception('Server error: ${e.response!.statusCode}');
    } else if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      throw Exception('Connection timeout');
    } else {
      throw Exception('Network error');
    }
  }
}
