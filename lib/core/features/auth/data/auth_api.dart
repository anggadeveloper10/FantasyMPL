import 'package:dio/dio.dart';
import 'package:mpl_indonesia/core/constants/api_constants.dart';
import 'package:mpl_indonesia/core/network/dio_client.dart';

import 'token_storage.dart';
import '../models/auth_session.dart';
import '../models/user_model.dart';

class AuthApi {
  AuthApi({Dio? dio}) : _dio = dio ?? DioClient.instance;

  final Dio _dio;

  Future<AuthSession> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await _dio.post(
      '${ApiConstants.auth}/register',
      data: {'name': name, 'email': email, 'password': password},
    );

    return _saveSession(response.data);
  }

  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    final response = await _dio.post(
      '${ApiConstants.auth}/login',
      data: {'email': email, 'password': password},
    );

    return _saveSession(response.data);
  }

  Future<AuthSession> _saveSession(dynamic responseData) async {
    final body = _asStringMap(responseData);

    if (body['success'] != true || body['data'] == null) {
      throw Exception(body['message'] ?? 'Autentikasi gagal');
    }

    final session = AuthSession.fromJson(_asStringMap(body['data']));

    if (session.accessToken.isEmpty || session.refreshToken.isEmpty) {
      throw Exception('Token autentikasi tidak valid');
    }

    await TokenStorage.saveTokens(
      accessToken: session.accessToken,
      refreshToken: session.refreshToken,
    );

    return session;
  }

  Future<UserModel> getProfile() async {
    final response = await _dio.get('${ApiConstants.auth}/me');

    final body = _asStringMap(response.data);

    if (body['success'] != true || body['data'] == null) {
      throw Exception(body['message'] ?? 'Gagal mengambil profil');
    }

    return UserModel.fromJson(_asStringMap(body['data']));
  }

  Future<UserModel> updateProfile({
    required String name,
    required String email,
  }) async {
    try {
      final response = await _dio.put(
        '${ApiConstants.auth}/me',
        data: {'name': name, 'email': email},
      );
      final body = _asStringMap(response.data);
      if (body['success'] != true || body['data'] == null) {
        throw Exception(body['message'] ?? 'Gagal memperbarui profil');
      }
      return UserModel.fromJson(_asStringMap(body['data']));
    } on DioException catch (error) {
      final data = error.response?.data;
      if (data is Map && data['message'] != null) {
        throw Exception(data['message'].toString());
      }
      throw Exception(error.message ?? 'Gagal memperbarui profil');
    }
  }

  Future<void> logout() async {
    final refreshToken = await TokenStorage.getRefreshToken();

    try {
      if (refreshToken != null) {
        try {
          await _dio.post(
            '${ApiConstants.auth}/logout',
            data: {'refreshToken': refreshToken},
          );
        } on DioException catch (error) {
          final statusCode = error.response?.statusCode;
          if (statusCode != null && statusCode >= 500) {
            rethrow;
          }
        }
      }
    } finally {
      await TokenStorage.clearTokens();
    }
  }

  Future<void> refresh({required String refreshToken}) async {
    final response = await _dio.post(
      '${ApiConstants.auth}/refresh',
      data: {'refreshToken': refreshToken},
    );

    final body = _asStringMap(response.data);
    if (body['success'] != true || body['data'] == null) {
      throw Exception(body['message'] ?? 'Gagal memperbarui token');
    }

    final data = _asStringMap(body['data']);
    final accessToken = data['accessToken']?.toString() ?? '';
    final newRefreshToken = data['refreshToken']?.toString() ?? '';

    if (accessToken.isEmpty || newRefreshToken.isEmpty) {
      throw Exception('Token autentikasi tidak valid');
    }

    await TokenStorage.saveTokens(
      accessToken: accessToken,
      refreshToken: newRefreshToken,
    );
  }

  Map<String, dynamic> _asStringMap(dynamic value) {
    if (value is Map) {
      return value.map((key, item) => MapEntry(key.toString(), item));
    }
    throw Exception('Respons dari server tidak valid');
  }
}
