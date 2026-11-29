import 'package:dio/dio.dart';

String authErrorMessage(Object? error) {
  if (error is DioException) {
    final data = error.response?.data;
    if (data is Map && data['message'] is String) {
      return data['message'] as String;
    }

    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout) {
      return 'Tidak dapat terhubung ke ${error.requestOptions.uri}. '
          'Untuk HP fisik, gunakan IP laptop di API_BASE_URL '
          '(contoh: http://192.168.1.9:3001/api) dan pastikan keduanya '
          'terhubung ke Wi-Fi yang sama.';
    }
  }

  return error.toString().replaceFirst('Exception: ', '');
}
