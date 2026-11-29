import 'package:flutter/foundation.dart';

class ApiConstants {
  ApiConstants._();

  static const String _configuredBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
  );

  static String get baseUrl {
    if (_configuredBaseUrl.isNotEmpty) {
      return _configuredBaseUrl;
    }

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://192.168.1.9:3001/api';
    }

    return 'http://127.0.0.1:3001/api';
  }

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);

  static const String health = '/health';
  static const String auth = '/auth';
  static const String teams = '/teams';
  static const String players = '/players';
  static const String tournaments = '/tournaments';
  static const String seasons = '/seasons';
  static const String matches = '/matches';
  static const String standings = '/standings';
  static const String statistics = '/statistics';
  static const String articles = '/articles';
  static const String weeklyAwards = '/weekly-awards';
}
