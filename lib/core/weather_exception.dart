import 'package:dio/dio.dart';

/// A readable message for the user, built from the kind of network failure.
class WeatherException implements Exception {
  const WeatherException(this.message);

  factory WeatherException.fromDio(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const WeatherException(
          'The server took too long to answer. Check your connection and try again.',
        );
      case DioExceptionType.connectionError:
        return const WeatherException(
          'No internet connection. Turn on Wi-Fi or mobile data and try again.',
        );
      case DioExceptionType.badCertificate:
        return const WeatherException(
          'The secure connection to the weather server failed.',
        );
      case DioExceptionType.badResponse:
        final int? status = error.response?.statusCode;
        if (status == 429) {
          return const WeatherException(
            'Too many requests right now. Wait a moment and try again.',
          );
        }
        return WeatherException(
          'The weather server answered with an error (code $status). Please try again.',
        );
      case DioExceptionType.cancel:
        return const WeatherException('The request was cancelled.');
      default:
        return const WeatherException(
          'Could not reach the weather server. Check your connection and try again.',
        );
    }
  }

  final String message;

  @override
  String toString() => message;
}
