import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

// Service untuk menangani komunikasi HTTP dengan backend Laravel.
class ApiService {
  // Membuat header request dan menyertakan token jika tersedia.
  Map<String, String> _headers(String? token) => {
        'Accept': 'application/json',
        'Content-Type': 'application/json',

        // Token digunakan Laravel Sanctum untuk memeriksa autentikasi.
        if (token != null) 'Authorization': 'Bearer $token',
      };

  // Mengambil data dari server menggunakan metode GET.
  Future<Map<String, dynamic>> get(
    String endpoint, {
    String? token,
  }) async {
    final response = await http
        .get(Uri.parse(endpoint), headers: _headers(token))
        .timeout(ApiConfig.timeout);

    return _handleResponse(response);
  }

  // Mengirim data baru ke server menggunakan metode POST.
  Future<Map<String, dynamic>> post(
    String endpoint, {
    Map<String, dynamic>? body,
    String? token,
  }) async {
    final response = await http
        .post(
          Uri.parse(endpoint),
          headers: _headers(token),

          // Mengubah data Map menjadi format JSON.
          body: jsonEncode(body ?? {}),
        )
        .timeout(ApiConfig.timeout);

    return _handleResponse(response);
  }

  // Memperbarui data yang sudah tersimpan menggunakan PUT.
  Future<Map<String, dynamic>> put(
    String endpoint, {
    Map<String, dynamic>? body,
    String? token,
  }) async {
    final response = await http
        .put(
          Uri.parse(endpoint),
          headers: _headers(token),
          body: jsonEncode(body ?? {}),
        )
        .timeout(ApiConfig.timeout);

    return _handleResponse(response);
  }

  // Menghapus data melalui endpoint DELETE.
  Future<Map<String, dynamic>> delete(
    String endpoint, {
    String? token,
  }) async {
    final response = await http
        .delete(Uri.parse(endpoint), headers: _headers(token))
        .timeout(ApiConfig.timeout);

    return _handleResponse(response);
  }

  // Mengubah status data menggunakan metode PATCH.
  Future<Map<String, dynamic>> patch(
    String endpoint, {
    String? token,
  }) async {
    final response = await http
        .patch(Uri.parse(endpoint), headers: _headers(token))
        .timeout(ApiConfig.timeout);

    return _handleResponse(response);
  }

  // Memeriksa dan mengolah respons yang dikirim oleh server.
  Map<String, dynamic> _handleResponse(http.Response response) {
    dynamic decoded;

    // Mengubah respons JSON menjadi objek Dart.
    try {
      decoded = jsonDecode(response.body);
    } catch (_) {
      throw Exception(
        'Respons server tidak valid. HTTP ${response.statusCode}',
      );
    }

    // Memastikan respons berbentuk objek JSON.
    if (decoded is! Map<String, dynamic>) {
      throw Exception('Format respons server tidak valid.');
    }

    // Menangani respons error dari backend.
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final errors = decoded['errors'];

      // Mengambil pesan validasi jika backend mengirimkannya.
      if (errors is Map) {
        final messages = errors.values
            .expand((value) => value is List ? value : [value])
            .join('\n');

        throw Exception(messages);
      }

      throw Exception(
        decoded['message'] ?? 'HTTP ${response.statusCode}',
      );
    }

    // Mengembalikan data jika request berhasil.
    return decoded;
  }
}