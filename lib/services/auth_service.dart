import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../config/api_config.dart';
import '../models/user_model.dart';
import 'api_service.dart';

// Service untuk mengelola login, token, data pengguna, dan lokasi.
class AuthService {
  // Membuat objek ApiService untuk berkomunikasi dengan Laravel.
  final ApiService _api = ApiService();

  // Nama key untuk menyimpan data pada SharedPreferences.
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'auth_user';
  static const String _latitudeKey = 'location_latitude';
  static const String _longitudeKey = 'location_longitude';

  // Melakukan login ke backend Laravel menggunakan username dan password.
  Future<UserModel> login({
    required String username,
    required String password,
  }) async {
    // Mengirim username dan password ke endpoint login Laravel.
    final response = await _api.post(
      ApiConfig.login,
      body: {'username': username, 'password': password},
    );

    // Memastikan backend menyatakan proses login berhasil.
    if (response['success'] != true) {
      throw Exception(response['message'] ?? 'Login gagal.');
    }

    // Mengambil token autentikasi dari respons Laravel.
    final token = response['token'] as String;

    // Mengubah data pengguna dari JSON menjadi UserModel.
    final user = UserModel.fromJson(response['user'] as Map<String, dynamic>);

    // Memastikan pengguna memiliki role yang diizinkan.
    if (!user.isAdmin && !user.isKasir) {
      throw Exception('Role pengguna tidak diizinkan.');
    }

    // Membuka penyimpanan lokal perangkat.
    final prefs = await SharedPreferences.getInstance();

    // Menyimpan token untuk autentikasi request berikutnya.
    await prefs.setString(_tokenKey, token);

    // Menyimpan informasi pengguna dalam format JSON.
    await prefs.setString(_userKey, jsonEncode(user.toJson()));

    // Mengembalikan data pengguna ke halaman login.
    return user;
  }

  // Menyimpan koordinat lokasi setelah pengguna menentukan lokasinya.
  Future<void> saveLocation({
    required double latitude,
    required double longitude,
  }) async {
    // Membuka penyimpanan lokal perangkat.
    final prefs = await SharedPreferences.getInstance();

    // Menyimpan nilai latitude yang sudah divalidasi.
    await prefs.setDouble(_latitudeKey, latitude);

    // Menyimpan nilai longitude yang sudah divalidasi.
    await prefs.setDouble(_longitudeKey, longitude);
  }

  // Mengambil data pengguna yang sedang memiliki sesi login.
  Future<UserModel?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);

    // Jika token tidak tersedia, berarti belum ada sesi login.
    if (token == null) return null;

    try {
      // Memeriksa token kepada backend Laravel.
      final response = await _api.get(ApiConfig.user, token: token);

      // Memastikan backend memberikan respons berhasil.
      if (response['success'] != true) return null;

      // Mengubah data pengguna dari JSON menjadi model.
      final user = UserModel.fromJson(response['user'] as Map<String, dynamic>);

      // Memperbarui informasi pengguna yang tersimpan.
      await prefs.setString(_userKey, jsonEncode(user.toJson()));

      return user;
    } catch (_) {
      // Menghapus sesi jika token tidak lagi valid.
      await clearSession();
      return null;
    }
  }

  // Mengambil token autentikasi yang tersimpan.
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  // Mengambil koordinat lokasi yang sebelumnya disimpan.
  Future<Map<String, double>?> getSavedLocation() async {
    final prefs = await SharedPreferences.getInstance();

    final latitude = prefs.getDouble(_latitudeKey);
    final longitude = prefs.getDouble(_longitudeKey);

    // Mengembalikan null jika salah satu koordinat belum tersedia.
    if (latitude == null || longitude == null) return null;

    // Mengembalikan koordinat dalam bentuk pasangan key dan value.
    return {'latitude': latitude, 'longitude': longitude};
  }

  // Mengakhiri sesi login melalui backend Laravel.
  Future<void> logout() async {
    final token = await getToken();

    try {
      // Mengirim request logout jika token tersedia.
      if (token != null) {
        await _api.post(ApiConfig.logout, token: token);
      }
    } finally {
      // Menghapus data sesi lokal meskipun request logout gagal.
      await clearSession();
    }
  }

  // Menghapus seluruh data autentikasi dan lokasi dari perangkat.
  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
    await prefs.remove(_latitudeKey);
    await prefs.remove(_longitudeKey);
  }
}
