import 'package:flutter/material.dart';

import 'screens/dashboard_screen.dart';
import 'config/app_routes.dart';
import 'models/user_model.dart';
import 'screens/login_screen.dart';
import 'screens/location_screen.dart';
import 'services/auth_service.dart';

// Class utama yang mengatur tampilan dan navigasi aplikasi.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // Nama aplikasi yang ditampilkan oleh sistem.
      title: 'Sistem Kasir UMKM Ayam Jagal',

      // Menghilangkan tulisan DEBUG pada tampilan aplikasi.
      debugShowCheckedModeBanner: false,

      // Mengatur tema warna utama aplikasi.
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFB71C1C),
          primary: const Color(0xFFB71C1C),
        ),
        scaffoldBackgroundColor: const Color(0xFFF8F8F8),
      ),

      // Menentukan halaman pertama yang dibuka.
      initialRoute: AppRoutes.login,

      // Mengatur navigasi berdasarkan nama route.
      onGenerateRoute: (settings) {
        switch (settings.name) {
          // Menampilkan halaman login.
          case AppRoutes.login:
            return MaterialPageRoute(builder: (_) => const LoginScreen());

          // Menampilkan halaman lokasi setelah login berhasil.
          case AppRoutes.location:
            final user = settings.arguments as UserModel;

            return MaterialPageRoute(
              builder: (_) => LocationScreen(user: user),
            );

          /// Menampilkan Dashboard Admin setelah login dan pengaturan lokasi.
          case AppRoutes.admin:
            final user = settings.arguments as UserModel;

            return MaterialPageRoute(
              builder: (_) => DashboardScreen(user: user),
            );

          // Menampilkan halaman sementara untuk Kasir.
          case AppRoutes.kasir:
            final user = settings.arguments as UserModel;

            return MaterialPageRoute(
              builder: (_) => RoleLandingScreen(user: user),
            );

          // Mengarahkan route yang tidak dikenal ke halaman login.
          default:
            return MaterialPageRoute(builder: (_) => const LoginScreen());
        }
      },
    );
  }
}

// Halaman sementara setelah proses login dan pengaturan lokasi.
// Halaman ini tetap dipertahankan agar tidak menimpa pekerjaan anggota tim.
class RoleLandingScreen extends StatelessWidget {
  // Menyimpan data pengguna yang berhasil login.
  final UserModel user;

  const RoleLandingScreen({super.key, required this.user});

  // Menjalankan proses logout melalui AuthService.
  Future<void> _logout(BuildContext context) async {
    try {
      // Mengirim permintaan logout ke backend dan menghapus sesi lokal.
      await AuthService().logout();

      if (!context.mounted) return;

      // Kembali ke login dan menghapus riwayat navigasi sebelumnya.
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.login,
        (route) => false,
      );
    } catch (error) {
      if (!context.mounted) return;

      // Menampilkan pesan jika proses logout gagal.
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Logout gagal: $error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    // Memeriksa role pengguna untuk menentukan informasi yang ditampilkan.
    final isAdmin = user.isAdmin;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sistem Kasir Ayam Jagal'),
        backgroundColor: const Color(0xFFB71C1C),
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        actions: [
          // Tombol untuk mengakhiri sesi pengguna.
          IconButton(
            onPressed: () => _logout(context),
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          ),
        ],
      ),

      // Menampilkan informasi pengguna setelah login dan lokasi selesai.
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Ikon dibedakan berdasarkan role pengguna.
              Icon(
                isAdmin ? Icons.admin_panel_settings : Icons.point_of_sale,
                size: 64,
                color: const Color(0xFFB71C1C),
              ),

              const SizedBox(height: 16),

              const Text(
                'Login dan Pengaturan Lokasi Berhasil',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 8),

              // Menampilkan nama pengguna dari backend Laravel.
              Text('Selamat datang, ${user.namaLengkap}'),

              const SizedBox(height: 8),

              // Menampilkan role pengguna.
              Text('Role: ${isAdmin ? 'Admin' : 'Kasir'}'),

              const SizedBox(height: 20),

              // Informasi bahwa halaman ini masih menunggu integrasi halaman tim.
              const Text(
                'Halaman tujuan masih dalam tahap integrasi.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
