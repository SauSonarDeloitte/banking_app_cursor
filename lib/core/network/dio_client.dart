import 'package:dio/dio.dart';

import '../config/app_config.dart';

/// Shared Dio HTTP client with base URL and interceptors.
class DioClient {
  DioClient(this._config) {
    _dio = Dio(
      BaseOptions(
        baseUrl: _config.apiBaseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
      ),
    );
    _dio.interceptors.add(LogInterceptor(requestBody: true, responseBody: true));
  }

  final AppConfig _config;
  late final Dio _dio;

  Dio get dio => _dio;
}
