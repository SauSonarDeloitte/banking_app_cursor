import 'package:dio/dio.dart';
import 'package:talker_dio_logger/talker_dio_logger.dart';
import 'package:talker/talker.dart';

import '../config/app_config.dart';

/// Shared Dio HTTP client with base URL and interceptors.
class DioClient {
  DioClient(this._config, this._talker) {
    _dio = Dio(
      BaseOptions(
        baseUrl: _config.apiBaseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
      ),
    );
    _dio.interceptors.add(
      TalkerDioLogger(
        talker: _talker,
        settings: const TalkerDioLoggerSettings(
          printRequestData: true,
          printResponseData: true,
        ),
      ),
    );
  }

  final AppConfig _config;
  final Talker _talker;
  late final Dio _dio;

  Dio get dio => _dio;
}
