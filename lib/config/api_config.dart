class ApiConfig {
  ApiConfig._();

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8000/api',
  );

  static const Duration timeout = Duration(seconds: 20);

  static String get login => '$baseUrl/login';
  static String get user => '$baseUrl/user';
  static String get logout => '$baseUrl/logout';
  static String get menu => '$baseUrl/menu';
  static String get adminMenus => '$baseUrl/admin/menus';
  static String get rekeningBank => '$baseUrl/rekening-bank';
  static String get transaksi => '$baseUrl/transaksi';
}
