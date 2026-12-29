import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'api_exception.dart';

/// The one place that talks to a server, with Dio.
///
/// Nothing calls it yet: all data is on the phone. When there is an API, start
/// the app with `--dart-define=API_URL=https://your-server.com` and use this
/// class inside the feature services, so no bloc or screen has to change.
class ApiClient {
  ApiClient({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: baseUrl,
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 30),
              headers: const {'Accept': 'application/json'},
            ),
          ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = _token;
          if (token != null) options.headers['Authorization'] = 'Bearer $token';
          handler.next(options);
        },
      ),
    );
    if (kDebugMode) {
      _dio.interceptors.add(
        LogInterceptor(requestHeader: false, responseHeader: false),
      );
    }
  }

  static const baseUrl = String.fromEnvironment('API_URL');

  /// False until an address is given, so services can skip the network.
  static bool get isReady => baseUrl.isNotEmpty;

  final Dio _dio;
  String? _token;

  void setToken(String? token) => _token = token;

  Future<T?> get<T>(String path, {Map<String, dynamic>? query}) =>
      _run(() => _dio.get<T>(path, queryParameters: query));

  Future<T?> post<T>(String path, {Object? body}) =>
      _run(() => _dio.post<T>(path, data: body));

  Future<T?> put<T>(String path, {Object? body}) =>
      _run(() => _dio.put<T>(path, data: body));

  Future<T?> delete<T>(String path) => _run(() => _dio.delete<T>(path));

  /// For clips, when there is cloud backup.
  Future<T?> upload<T>(
    String path, {
    required String filePath,
    String field = 'file',
    void Function(int sent, int total)? onProgress,
  }) => _run(
    () async => _dio.post<T>(
      path,
      data: FormData.fromMap({field: await MultipartFile.fromFile(filePath)}),
      onSendProgress: onProgress,
    ),
  );

  Future<T?> _run<T>(Future<Response<T>> Function() call) async {
    try {
      return (await call()).data;
    } on DioException catch (e) {
      throw ApiException.from(e);
    }
  }
}
