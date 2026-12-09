import '../config/api_config.dart';
import '../models/admin_menu_model.dart';
import 'api_service.dart';
import 'auth_service.dart';

class MenuManagementService {
  final ApiService _api = ApiService();
  final AuthService _auth = AuthService();

  // Mengambil token login Admin.
  Future<String> _token() async {
    final token = await _auth.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Sesi login tidak ditemukan. Silakan login kembali.');
    }

    return token;
  }

  // Mengambil seluruh menu dari database.
  Future<List<AdminMenuModel>> fetchMenus() async {
    final token = await _token();

    final response = await _api.get(ApiConfig.adminMenus, token: token);

    if (response['success'] != true) {
      throw Exception(response['message'] ?? 'Gagal mengambil data menu.');
    }

    final data = response['data'] as List? ?? [];

    return data
        .map(
          (item) =>
              AdminMenuModel.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList();
  }

  // Menambahkan menu baru.
  Future<void> createMenu({
    required String name,
    required String description,
    required String category,
    required double price,
  }) async {
    final token = await _token();

    final response = await _api.post(
      ApiConfig.adminMenus,
      token: token,
      body: {
        'nama_menu': name,
        'deskripsi': description,
        'kategori': category,
        'harga': price,
      },
    );

    if (response['success'] != true) {
      throw Exception(response['message'] ?? 'Gagal menambahkan menu.');
    }
  }

  // Memperbarui informasi menu.
  Future<void> updateMenu({
    required int id,
    required String name,
    required String description,
    required String category,
    required double price,
  }) async {
    final token = await _token();

    final response = await _api.put(
      '${ApiConfig.adminMenus}/$id',
      token: token,
      body: {
        'nama_menu': name,
        'deskripsi': description,
        'kategori': category,
        'harga': price,
      },
    );

    if (response['success'] != true) {
      throw Exception(response['message'] ?? 'Gagal memperbarui menu.');
    }
  }

  // Menghapus menu dari database.
  Future<void> deleteMenu(int id) async {
    final token = await _token();

    final response = await _api.delete(
      '${ApiConfig.adminMenus}/$id',
      token: token,
    );

    if (response['success'] != true) {
      throw Exception(response['message'] ?? 'Gagal menghapus menu.');
    }
  }

  // Mengubah status ketersediaan menu.
  Future<AdminMenuModel> toggleStatus(int id) async {
    final token = await _token();

    final response = await _api.patch(
      '${ApiConfig.adminMenus}/$id/status',
      token: token,
    );

    if (response['success'] != true) {
      throw Exception(response['message'] ?? 'Gagal mengubah status menu.');
    }

    return AdminMenuModel.fromJson(
      Map<String, dynamic>.from(response['data'] as Map),
    );
  }
}
