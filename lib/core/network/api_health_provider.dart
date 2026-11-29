import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';

import 'dio_client.dart';
import '../constants/api_constants.dart';

final dioProvider = Provider<Dio>((ref) {
  return DioClient.instance;
});

final apiHealthProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final dio = ref.watch(dioProvider);

  final response = await dio.get(ApiConstants.health);

  return Map<String, dynamic>.from(response.data);
});
