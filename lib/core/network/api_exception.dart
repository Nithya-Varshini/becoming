import 'package:dio/dio.dart';

/// An error the app can show to a person.
class ApiException implements Exception {
  const ApiException(this.message, {this.status});

  factory ApiException.from(DioException e) {
    final status = e.response?.statusCode;
    final message = switch (e.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => 'The server took too long to answer.',
      DioExceptionType.connectionError => 'No internet connection.',
      DioExceptionType.cancel => 'Stopped.',
      _ =>
        status == 401
            ? 'Please sign in again.'
            : 'Something went wrong. Please try again.',
    };
    return ApiException(message, status: status);
  }

  final String message;
  final int? status;

  @override
  String toString() => message;
}
