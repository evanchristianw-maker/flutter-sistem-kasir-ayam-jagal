class ApiConfig {
  ApiConfig._();

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000/api',
  );

  static const Duration timeout = Duration(seconds: 20);

  static String get login => '$baseUrl/login';
  static String get user => '$baseUrl/user';
  static String get logout => '$baseUrl/logout';
}
