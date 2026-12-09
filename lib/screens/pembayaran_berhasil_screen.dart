import 'package:flutter/material.dart';

import '../models/transaction_model.dart';

class PembayaranBerhasilScreen extends StatelessWidget {
  static const Color primaryRed = Color(0xFFCE0000);
  static const Color successGreen = Color(0xFF16834A);

  final TransactionModel transaction;

  const PembayaranBerhasilScreen({super.key, required this.transaction});

  // Format angka menjadi mata uang Rupiah.
  String _formatRupiah(double value) {
    final formatted = value.toInt().toString();
    final result = StringBuffer();

    for (int i = 0; i < formatted.length; i++) {
      if (i > 0 && (formatted.length - i) % 3 == 0) {
        result.write('.');
      }
      result.write(formatted[i]);
    }

    return 'Rp$result';
  }

  // Mengubah kode pembayaran menjadi nama metode.
  String _paymentMethodName(String method) {
    switch (method) {
      case 'tunai':
        return 'Tunai';
      case 'qris':
        return 'QRIS';
      case 'transfer':
        return 'Transfer Bank';
      default:
        return method.toUpperCase();
    }
  }

  // Menampilkan satu baris informasi transaksi.
  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.black54)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Transfer dengan status menunggu memerlukan verifikasi kasir.
    final menungguKonfirmasi =
        transaction.metodePembayaran == 'transfer' &&
        transaction.statusPembayaran.toLowerCase().contains('menunggu');

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: Text(
          menungguKonfirmasi ? 'Menunggu Konfirmasi' : 'Pembayaran Berhasil',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: primaryRed,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.all(22),
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  children: [
                    // Ikon status pembayaran.
                    Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        color: menungguKonfirmasi
                            ? const Color(0xFFFFF3E0)
                            : const Color(0xFFE8F5EC),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        menungguKonfirmasi
                            ? Icons.access_time
                            : Icons.check_circle,
                        color: menungguKonfirmasi
                            ? Colors.orange
                            : successGreen,
                        size: 55,
                      ),
                    ),
                    const SizedBox(height: 17),
                    Text(
                      menungguKonfirmasi
                          ? 'Menunggu Konfirmasi Pembayaran'
                          : 'Pembayaran Berhasil!',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      menungguKonfirmasi
                          ? 'Transaksi berhasil dibuat. Silakan tunggu kasir memverifikasi pembayaran Anda.'
                          : 'Transaksi telah berhasil dibuat.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 25),

                    // Total pembayaran.
                    Text(
                      _formatRupiah(transaction.totalHarga),
                      style: const TextStyle(
                        color: primaryRed,
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Divider(),

                    // Informasi transaksi.
                    _buildInfoRow(
                      'Nomor Transaksi',
                      transaction.nomorTransaksi,
                    ),
                    _buildInfoRow(
                      'Metode Pembayaran',
                      _paymentMethodName(transaction.metodePembayaran),
                    ),
                    _buildInfoRow('Status Transaksi', transaction.status),
                    _buildInfoRow(
                      'Status Pembayaran',
                      transaction.statusPembayaran,
                    ),

                    // Detail uang tunai hanya untuk pembayaran tunai.
                    if (transaction.metodePembayaran == 'tunai') ...[
                      _buildInfoRow(
                        'Uang Dibayarkan',
                        _formatRupiah(transaction.uangDibayarkan),
                      ),
                      _buildInfoRow(
                        'Kembalian',
                        _formatRupiah(transaction.kembalian),
                      ),
                    ],

                    const Divider(height: 28),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Rincian Pesanan',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Daftar menu dan subtotal setiap produk.
                    ...transaction.details.map((detail) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 13),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    detail.namaMenu,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${detail.jumlah} x ${_formatRupiah(detail.hargaSatuan)}',
                                    style: const TextStyle(
                                      color: Colors.black54,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              _formatRupiah(detail.subtotal),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),

                    const Divider(height: 25),

                    // Total akhir transaksi.
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total Pembayaran',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        Text(
                          _formatRupiah(transaction.totalHarga),
                          style: const TextStyle(
                            color: primaryRed,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Kembali ke halaman kasir.
              SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.pop(context, true),
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Kembali ke Kasir'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryRed,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
