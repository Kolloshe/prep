import 'package:dio/dio.dart';

class DioClient {
  DioClient._();

  static Dio create() {
    final dio = Dio(
      BaseOptions(
        baseUrl: 'https://fakestoreapi.com',
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {'Accept': 'application/json'},
      ),
    );

    // Add an auth/logging interceptor here if needed:
    // dio.interceptors.add(LogInterceptor(responseBody: false));

    return dio;
  }
}