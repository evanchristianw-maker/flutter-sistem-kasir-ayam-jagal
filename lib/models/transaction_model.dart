class TransactionModel {
  final int id;
  final String nomorTransaksi;
  final int userId;
  final double totalHarga;
  final String metodePembayaran;
  final double uangDibayarkan;
  final double kembalian;
  final String status;
  final String statusPembayaran;
  final List<TransactionDetailModel> details;

  TransactionModel({
    required this.id,
    required this.nomorTransaksi,
    required this.userId,
    required this.totalHarga,
    required this.metodePembayaran,
    required this.uangDibayarkan,
    required this.kembalian,
    required this.status,
    required this.statusPembayaran,
    required this.details,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'] ?? 0,
      nomorTransaksi: json['nomor_transaksi'] ?? '',
      userId: json['user_id'] ?? 0,
      totalHarga: _toDouble(json['total_harga']),
      metodePembayaran: json['metode_pembayaran'] ?? '',
      uangDibayarkan: _toDouble(json['uang_dibayarkan']),
      kembalian: _toDouble(json['kembalian']),
      status: json['status'] ?? '',
      statusPembayaran: json['status_pembayaran'] ?? '',
      details: (json['detail_transaksis'] as List? ?? [])
          .map(
            (item) =>
                TransactionDetailModel.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
    );
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0;
    return double.tryParse(value.toString()) ?? 0;
  }
}

class TransactionDetailModel {
  final int id;
  final int menuId;
  final String namaMenu;
  final double hargaSatuan;
  final int jumlah;
  final double subtotal;

  TransactionDetailModel({
    required this.id,
    required this.menuId,
    required this.namaMenu,
    required this.hargaSatuan,
    required this.jumlah,
    required this.subtotal,
  });

  factory TransactionDetailModel.fromJson(Map<String, dynamic> json) {
    final menu = json['menu'] as Map<String, dynamic>? ?? {};

    return TransactionDetailModel(
      id: json['id'] ?? 0,
      menuId: json['menu_id'] ?? 0,
      namaMenu: menu['nama_menu'] ?? '',
      hargaSatuan: _toDouble(json['harga_satuan']),
      jumlah: json['jumlah'] ?? 0,
      subtotal: _toDouble(json['subtotal']),
    );
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0;
    return double.tryParse(value.toString()) ?? 0;
  }
}
