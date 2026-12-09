import '../config/api_config.dart';
import 'api_service.dart';
import 'auth_service.dart';

// Service untuk mengambil data Dashboard Admin dari Laravel.
class DashboardService {
  final ApiService _api = ApiService();
  final AuthService _auth = AuthService();

  Future<Map<String, dynamic>> fetchDashboard() async {
    // Ambil token login yang tersimpan.
    final token = await _auth.getToken();

    if (token == null) {
      throw Exception('Sesi login tidak ditemukan. Silakan login kembali.');
    }

    // Ambil data dashboard dari API Laravel.
    final response = await _api.get(
      '${ApiConfig.baseUrl}/admin/dashboard',
      token: token,
    );

    if (response['success'] != true) {
      throw Exception(response['message'] ?? 'Gagal mengambil data dashboard.');
    }

    // Kembalikan data ringkasan, grafik, dan riwayat transaksi.
    return response['data'] as Map<String, dynamic>;
  }
}