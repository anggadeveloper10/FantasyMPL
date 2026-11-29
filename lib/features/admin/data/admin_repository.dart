import 'package:dio/dio.dart';

import '../../../core/network/dio_client.dart';
import '../models/admin_dashboard_model.dart';

class AdminRepository {
  Future<AdminDashboardModel> getDashboard() async {
    try {
      final response = await DioClient.instance.get('/admin/dashboard');

      final responseData = response.data;

      if (responseData is! Map) {
        throw Exception('Format respons dashboard tidak valid');
      }

      final json = Map<String, dynamic>.from(responseData);
      final data = json['data'];

      if (data is Map) {
        return AdminDashboardModel.fromJson(Map<String, dynamic>.from(data));
      }

      return AdminDashboardModel.fromJson(json);
    } on DioException catch (e) {
      final message = e.response?.data is Map
          ? e.response?.data['message']?.toString()
          : null;

      throw Exception(message ?? e.message ?? 'Gagal mengambil data dashboard');
    }
  }
}
