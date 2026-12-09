import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_routes.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

// Halaman login utama Sistem Kasir UMKM Ayam Jagal.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Mengelola validasi username dan password.
  final _formKey = GlobalKey<FormState>();

  // Controller untuk membaca input username.
  final _usernameController = TextEditingController();

  // Controller untuk membaca input password.
  final _passwordController = TextEditingController();

  // Service untuk mengirim proses autentikasi ke Laravel.
  final AuthService _authService = AuthService();

  // Mengatur kondisi loading ketika login berlangsung.
  bool _isLoadingLogin = false;

  // Mengatur apakah password ditampilkan atau disembunyikan.
  bool _obscurePassword = true;

  // Menyimpan pilihan Ingat Saya.
  bool _rememberMe = false;

  // Warna utama halaman login.
  static const Color _primaryRed = Color(0xFFCE0000);

  @override
  void initState() {
    super.initState();

    // Memuat username yang pernah disimpan sebelumnya.
    _loadRememberedUsername();
  }

  @override
  void dispose() {
    // Membersihkan controller ketika halaman ditutup.
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // Mengambil username yang tersimpan jika Ingat Saya aktif.
  Future<void> _loadRememberedUsername() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    final savedUsername = prefs.getString('remembered_username');

    if (savedUsername != null && savedUsername.isNotEmpty) {
      setState(() {
        _usernameController.text = savedUsername;
        _rememberMe = true;
      });
    }
  }

  // Menyimpan atau menghapus username sesuai pilihan Ingat Saya.
  Future<void> _saveRememberedUsername() async {
    final prefs = await SharedPreferences.getInstance();

    if (_rememberMe) {
      // Hanya username yang disimpan, bukan password.
      await prefs.setString(
        'remembered_username',
        _usernameController.text.trim(),
      );
    } else {
      // Menghapus username jika Ingat Saya tidak dipilih.
      await prefs.remove('remembered_username');
    }
  }

  // Melakukan login tanpa meminta lokasi GPS.
  Future<void> _login() async {
    // Memeriksa apakah username dan password sudah diisi.
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoadingLogin = true;
    });

    try {
      // Menyimpan username sesuai pilihan Ingat Saya.
      await _saveRememberedUsername();

      // Mengirim username dan password ke backend Laravel.
      final UserModel user = await _authService.login(
        username: _usernameController.text.trim(),
        password: _passwordController.text,
      );

      if (!mounted) return;

      // Login berhasil, pengguna diarahkan ke halaman lokasi.
      // Data pengguna diteruskan agar role tetap diketahui.
      Navigator.pushReplacementNamed(
        context,
        AppRoutes.location,
        arguments: user,
      );
    } catch (error) {
      if (!mounted) return;

      // Mengambil pesan error tanpa awalan Exception.
      final message = error.toString().replaceFirst('Exception: ', '');

      // Menampilkan pesan jika autentikasi gagal.
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red.shade700),
      );
    } finally {
      // Menghentikan indikator loading setelah login selesai.
      if (mounted) {
        setState(() {
          _isLoadingLogin = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Menggunakan warna merah sebagai latar utama.
      backgroundColor: _primaryRed,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Membatasi lebar konten agar nyaman dilihat di layar besar.
            final contentWidth = constraints.maxWidth > 650
                ? 500.0
                : constraints.maxWidth - 36;

            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 24,
                ),
                child: SizedBox(
                  width: contentWidth,
                  child: Column(
                    children: [
                      // Logo ayam jago diperbesar agar terlihat jelas.
                      Image.asset(
                        'assets/images/logo_ayam_jagal.png',
                        width: 145,
                        height: 125,
                        fit: BoxFit.contain,
                      ),

                      const SizedBox(height: 10),

                      // Judul aplikasi diperbesar dan dibuat lebih tegas.
                      const Text(
                        'SISTEM KASIR',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 27,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.2,
                        ),
                      ),

                      const SizedBox(height: 3),

                      // Nama UMKM ditampilkan lebih besar di bawah judul.
                      const Text(
                        'UMKM AYAM JAGAL',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),

                      const SizedBox(height: 18),

                      // Gambar ayam panggang diperbesar secara proporsional.
                      Image.asset(
                        'assets/images/ayam_panggang.png',
                        width: 320,
                        height: 175,
                        fit: BoxFit.contain,
                      ),

                      const SizedBox(height: 12),

                      // Kartu putih berisi formulir autentikasi.
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(26),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.15),
                              blurRadius: 16,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Judul formulir login.
                              const Text(
                                'Selamat Datang',
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 23,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 6),

                              // Deskripsi singkat halaman login.
                              const Text(
                                'Silakan login untuk mengakses sistem kasir.',
                                style: TextStyle(
                                  color: Colors.black54,
                                  fontSize: 12,
                                ),
                              ),

                              const SizedBox(height: 24),

                              // Label input username.
                              const Text(
                                'Username',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),

                              const SizedBox(height: 8),

                              // Input username untuk autentikasi.
                              TextFormField(
                                controller: _usernameController,
                                enabled: !_isLoadingLogin,
                                textInputAction: TextInputAction.next,
                                decoration: InputDecoration(
                                  hintText: 'Masukkan username',
                                  prefixIcon: const Icon(Icons.person_outline),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                validator: (value) {
                                  // Username tidak boleh kosong.
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Username wajib diisi.';
                                  }
                                  return null;
                                },
                              ),

                              const SizedBox(height: 18),

                              // Label input password.
                              const Text(
                                'Password',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),

                              const SizedBox(height: 8),

                              // Input password dengan fitur tampil/sembunyi.
                              TextFormField(
                                controller: _passwordController,
                                enabled: !_isLoadingLogin,
                                obscureText: _obscurePassword,
                                textInputAction: TextInputAction.done,
                                onFieldSubmitted: (_) {
                                  // Menjalankan login ketika Enter ditekan.
                                  if (!_isLoadingLogin) {
                                    _login();
                                  }
                                },
                                decoration: InputDecoration(
                                  hintText: 'Masukkan password',
                                  prefixIcon: const Icon(Icons.lock_outline),
                                  suffixIcon: IconButton(
                                    // Mengubah kondisi tampil/sembunyi password.
                                    onPressed: () {
                                      setState(() {
                                        _obscurePassword = !_obscurePassword;
                                      });
                                    },
                                    icon: Icon(
                                      _obscurePassword
                                          ? Icons.visibility
                                          : Icons.visibility_off,
                                    ),
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                validator: (value) {
                                  // Password tidak boleh kosong.
                                  if (value == null || value.isEmpty) {
                                    return 'Password wajib diisi.';
                                  }
                                  return null;
                                },
                              ),

                              const SizedBox(height: 10),

                              // Checkbox untuk mengingat username tanpa ListTile.
                              Row(
                                children: [
                                  // Mengatur kondisi checkbox Ingat Saya.
                                  Checkbox(
                                    value: _rememberMe,
                                    activeColor: _primaryRed,
                                    onChanged: _isLoadingLogin
                                        ? null
                                        : (value) {
                                            setState(() {
                                              _rememberMe = value ?? false;
                                            });
                                          },
                                  ),

                                  // Menampilkan label checkbox.
                                  const Text(
                                    'Ingat saya',
                                    style: TextStyle(fontSize: 12),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 16),

                              // Tombol login menuju proses autentikasi Laravel.
                              SizedBox(
                                height: 50,
                                child: ElevatedButton(
                                  onPressed: _isLoadingLogin ? null : _login,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: _primaryRed,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  child: _isLoadingLogin
                                      ? const SizedBox(
                                          width: 22,
                                          height: 22,
                                          child: CircularProgressIndicator(
                                            color: Colors.white,
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Text(
                                          'LOGIN',
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                ),
                              ),

                              const SizedBox(height: 18),

                              // Identitas UMKM pada bagian bawah formulir.
                              const Text(
                                'UMKM Ayam Jagal',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.black45,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

