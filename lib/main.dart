// Mengimpor library utama Flutter.
import 'package:flutter/material.dart';

// Mengimpor konfigurasi utama aplikasi.
import 'app.dart';

// Fungsi utama yang pertama kali dijalankan oleh Flutter.
void main() {
  // Memastikan binding Flutter sudah siap sebelum menjalankan aplikasi.
  WidgetsFlutterBinding.ensureInitialized();

  // Menjalankan aplikasi dengan MyApp sebagai widget utama.
  runApp(const MyApp());
}
