// Class untuk menyimpan alamat endpoint API Laravel.
class ApiConfig {
  ApiConfig._();

  // Alamat utama backend Laravel.
  // Bisa diganti saat menjalankan Flutter menggunakan --dart-define.
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8000/api',
  );

  // Batas waktu maksimal setiap request API.
  static const Duration timeout = Duration(seconds: 20);

  // Endpoint autentikasi pengguna.
  static String get login => '$baseUrl/login';
  static String get user => '$baseUrl/user';
  static String get logout => '$baseUrl/logout';

  // Endpoint menu dan rekening untuk Kasir.
  static String get menu => '$baseUrl/menu';
  static String get adminMenus => '$baseUrl/admin/menus';
  static String get rekeningBank => '$baseUrl/rekening-bank';

  // Endpoint khusus Admin untuk mengelola rekening bank.
  static String get adminRekeningBank =>
      '$baseUrl/admin/rekening-bank';

  // Endpoint laporan keuangan.
  static String get laporanKeuangan =>
      '$baseUrl/laporan/keuangan';

  // Endpoint transaksi penjualan.
  static String get transaksi => '$baseUrl/transaksi';
}
