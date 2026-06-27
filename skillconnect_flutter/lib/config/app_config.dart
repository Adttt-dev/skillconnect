class AppConfig {
  static const String baseUrl = 'https://jerome-unmourning-faustino.ngrok-free.dev';
  static const String apiUrl = '$baseUrl/api';
  static const String storageUrl = '$baseUrl/storage';

  // SharedPreferences keys
  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';

  // App info
  static const String appName = 'SkillConnect';
  static const String appVersion = '1.0.0';

  // Pagination
  static const int defaultPageSize = 10;

  // Payment methods
  static const List<String> paymentMethods = [
    'BCA',
    'BNI',
    'BRI',
    'Mandiri',
    'GoPay',
    'OVO',
    'Dana',
  ];
}