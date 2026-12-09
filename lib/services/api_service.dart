import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';

class ApiService {
  // Mengirim data baru ke server.
  Future<Map<String, dynamic>> post(
    String endpoint, {
    Map<String, dynamic>? body,
    String? token,
  }) async {
    final response = await http
        .post(
          Uri.parse(endpoint),
          headers: _headers(token),
          body: jsonEncode(body ?? {}),
        )
        .timeout(ApiConfig.timeout);

    return _handleResponse(response);
  }

  // Mengambil data dari server.
  Future<Map<String, dynamic>> get(String endpoint, {String? token}) async {
    final response = await http
        .get(Uri.parse(endpoint), headers: _headers(token))
        .timeout(ApiConfig.timeout);

    return _handleResponse(response);
  }

  // Memperbarui seluruh data menu.
  Future<Map<String, dynamic>> put(
    String endpoint, {
    required Map<String, dynamic> body,
    String? token,
  }) async {
    final response = await http
        .put(
          Uri.parse(endpoint),
          headers: _headers(token),
          body: jsonEncode(body),
        )
        .timeout(ApiConfig.timeout);

    return _handleResponse(response);
  }

  // Memperbarui status menu.
  Future<Map<String, dynamic>> patch(
    String endpoint, {
    Map<String, dynamic>? body,
    String? token,
  }) async {
    final response = await http
        .patch(
          Uri.parse(endpoint),
          headers: _headers(token),
          body: jsonEncode(body ?? {}),
        )
        .timeout(ApiConfig.timeout);

    return _handleResponse(response);
  }

  // Menghapus data menu.
  Future<Map<String, dynamic>> delete(String endpoint, {String? token}) async {
    final response = await http
        .delete(Uri.parse(endpoint), headers: _headers(token))
        .timeout(ApiConfig.timeout);

    return _handleResponse(response);
  }

  // Menyiapkan header JSON dan autentikasi Sanctum.
  Map<String, String> _headers(String? token) => {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    if (token != null) 'Authorization': 'Bearer $token',
  };

  // Memeriksa respons HTTP dari Laravel.
  Map<String, dynamic> _handleResponse(http.Response response) {
    dynamic decoded;

    try {
      decoded = jsonDecode(response.body);
    } catch (_) {
      throw Exception(
        'Respons server tidak valid. HTTP ${response.statusCode}',
      );
    }

    if (decoded is! Map<String, dynamic>) {
      throw Exception('Format respons server tidak valid.');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = decoded['message'] ?? 'HTTP ${response.statusCode}';
      throw Exception(message);
    }

    return decoded;
  }
}
