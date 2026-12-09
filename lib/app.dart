import 'package:flutter/material.dart';

import 'config/app_routes.dart';
import 'models/user_model.dart';
import 'screens/dashboard_screen.dart';
import 'screens/login_screen.dart';
import 'screens/location_screen.dart';
import 'screens/transaksi_screen.dart';
import 'services/auth_service.dart';

// Class utama yang mengatur tampilan dan navigasi aplikasi.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sistem Kasir UMKM Ayam Jagal',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFB71C1C),
          primary: const Color(0xFFB71C1C),
        ),
        scaffoldBackgroundColor: const Color(0xFFF8F8F8),
      ),
      initialRoute: AppRoutes.login,
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case AppRoutes.login:
            return MaterialPageRoute(builder: (_) => const LoginScreen());

          case AppRoutes.location:
            final user = settings.arguments as UserModel;
            return MaterialPageRoute(
              builder: (_) => LocationScreen(user: user),
            );

          // Admin diarahkan ke Dashboard Admin.
          case AppRoutes.admin:
            final user = settings.arguments as UserModel;
            return MaterialPageRoute(
              builder: (_) => DashboardScreen(user: user),
            );

          // Kasir diarahkan ke halaman transaksi.
          case AppRoutes.kasir:
            final user = settings.arguments as UserModel;
            return MaterialPageRoute(
              builder: (_) => TransaksiScreen(user: user),
            );

          default:
            return MaterialPageRoute(builder: (_) => const LoginScreen());
        }
      },
    );
  }
}

// Halaman sementara tetap dipertahankan untuk kebutuhan integrasi tim.
class RoleLandingScreen extends StatelessWidget {
  final UserModel user;

  const RoleLandingScreen({super.key, required this.user});

  Future<void> _logout(BuildContext context) async {
    try {
      await AuthService().logout();

      if (!context.mounted) return;

      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.login,
        (route) => false,
      );
    } catch (error) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Logout gagal: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = user.isAdmin;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sistem Kasir Ayam Jagal'),
        backgroundColor: const Color(0xFFB71C1C),
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            onPressed: () => _logout(context),
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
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
              Text('Selamat datang, ${user.namaLengkap}'),
              const SizedBox(height: 8),
              Text('Role: ${isAdmin ? 'Admin' : 'Kasir'}'),
              const SizedBox(height: 20),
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
