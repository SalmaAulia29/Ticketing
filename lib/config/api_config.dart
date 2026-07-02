import 'package:dio/dio.dart';
import '../utils/constants.dart';

class ApiConfig {
  static Dio getDio() {
    final dio = Dio(BaseOptions(
      baseUrl: AppConstants.baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    // Interceptor untuk logging
    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        print('${options.method} ${options.path}');
        print('Headers: ${options.headers}');
        print('Data: ${options.data}');
        return handler.next(options);
      },
      onResponse: (response, handler) {
        print(' ${response.statusCode} ${response.data}');
        return handler.next(response);
      },
      onError: (error, handler) {
        print(' ${error.message}');
        print(' ${error.response?.data}');
        return handler.next(error);
      },
    ));

    return dio;
  }

  static String getFullUrl(String path) {
    return '${AppConstants.baseUrl}$path';
  }
}