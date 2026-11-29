import 'package:dio/dio.dart';
import 'package:mpl_indonesia/core/constants/api_constants.dart';
import 'package:mpl_indonesia/core/features/auth/data/token_storage.dart';

class DioClient {
  DioClient._();

  static const String _retryKey = 'auth_retry';

  static Future<bool>? _refreshing;

  static final Dio instance = _createDio();

  static Dio _createDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: ApiConstants.connectTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
        sendTimeout: const Duration(seconds: 15),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final accessToken = await TokenStorage.getAccessToken();

          if (accessToken != null && accessToken.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $accessToken';
          }

          handler.next(options);
        },
        onError: (error, handler) async {
          final request = error.requestOptions;
          final path = request.path;

          final isAuthEndpoint =
              path.endsWith('/auth/login') ||
              path.endsWith('/auth/register') ||
              path.endsWith('/auth/refresh') ||
              path.endsWith('/auth/logout');

          if (error.response?.statusCode != 401 ||
              request.extra[_retryKey] == true ||
              isAuthEndpoint) {
            handler.next(error);
            return;
          }

          try {
            final refreshed = await _refreshAccessTokenOnce();

            if (!refreshed) {
              handler.next(error);
              return;
            }

            final newAccessToken = await TokenStorage.getAccessToken();

            if (newAccessToken == null) {
              handler.next(error);
              return;
            }

            request.headers['Authorization'] = 'Bearer $newAccessToken';

            request.extra[_retryKey] = true;

            final response = await dio.fetch(request);
            handler.resolve(response);
          } catch (_) {
            _refreshing = null;
            handler.next(error);
          }
        },
      ),
    );

    return dio;
  }

  static Future<bool> _refreshAccessTokenOnce() async {
    final refreshing = _refreshing;
    if (refreshing != null) {
      return refreshing;
    }

    final future = _refreshAccessToken();
    _refreshing = future;

    try {
      return await future;
    } finally {
      if (identical(_refreshing, future)) {
        _refreshing = null;
      }
    }
  }

  static Future<bool> _refreshAccessToken() async {
    final refreshToken = await TokenStorage.getRefreshToken();

    if (refreshToken == null || refreshToken.isEmpty) {
      await TokenStorage.clearTokens();
      return false;
    }

    try {
      // Menggunakan Dio terpisah agar tidak memicu
      // interceptor refresh yang sama.
      final refreshDio = Dio(
        BaseOptions(
          baseUrl: ApiConstants.baseUrl,
          connectTimeout: ApiConstants.connectTimeout,
          receiveTimeout: ApiConstants.receiveTimeout,
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
        ),
      );

      final response = await refreshDio.post(
        '${ApiConstants.auth}/refresh',
        data: {'refreshToken': refreshToken},
      );

      if (response.data is! Map) {
        await TokenStorage.clearTokens();
        return false;
      }

      final body = Map<String, dynamic>.from(response.data as Map);

      if (body['success'] != true || body['data'] == null) {
        await TokenStorage.clearTokens();
        return false;
      }

      if (body['data'] is! Map) {
        await TokenStorage.clearTokens();
        return false;
      }

      final data = Map<String, dynamic>.from(body['data'] as Map);

      final accessToken = data['accessToken']?.toString();
      final newRefreshToken = data['refreshToken']?.toString();

      if (accessToken == null ||
          accessToken.isEmpty ||
          newRefreshToken == null ||
          newRefreshToken.isEmpty) {
        await TokenStorage.clearTokens();
        return false;
      }

      await TokenStorage.saveTokens(
        accessToken: accessToken,
        refreshToken: newRefreshToken,
      );

      return true;
    } on DioException catch (error) {
      final statusCode = error.response?.statusCode;
      if (statusCode == 401 || statusCode == 403) {
        await TokenStorage.clearTokens();
      }
      return false;
    } catch (_) {
      return false;
    }
  }
}
