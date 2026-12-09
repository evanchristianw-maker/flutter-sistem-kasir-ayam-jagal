// Kumpulan nama route atau alamat navigasi dalam aplikasi.
class AppRoutes {
  // Constructor privat agar class ini tidak dibuat menjadi objek.
  AppRoutes._();

  // Route untuk halaman login.
  static const String login = '/login';

  // Route untuk halaman pengaturan lokasi setelah login.
  static const String location = '/location';

  // Route untuk halaman utama Admin.
  static const String admin = '/admin';

  // Route untuk halaman utama Kasir.
  static const String kasir = '/kasir';
}
