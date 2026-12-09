import 'package:flutter/material.dart';

import '../models/transaction_model.dart';

class PembayaranBerhasilScreen extends StatelessWidget {
  // Menentukan warna utama halaman.
  static const Color primaryRed = Color(0xFFCE0000);
  static const Color successGreen = Color(0xFF16834A);

  // Menyimpan data transaksi dari respons Laravel.
  final TransactionModel transaction;

  const PembayaranBerhasilScreen({super.key, required this.transaction});

  // Mengubah angka menjadi format mata uang Rupiah.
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

  // Mengubah kode metode pembayaran menjadi nama yang mudah dibaca.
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

  // Membuat baris informasi transaksi.
  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Menampilkan nama informasi.
          Text(label, style: const TextStyle(color: Colors.black54)),

          // Menampilkan nilai informasi.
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
    // Memeriksa apakah pembayaran transfer masih menunggu konfirmasi.
    final menungguKonfirmasi =
        transaction.metodePembayaran == 'transfer' &&
        transaction.statusPembayaran.toLowerCase().contains('menunggu');
    return Scaffold(
      // Menggunakan latar belakang abu-abu muda.
      backgroundColor: const Color(0xFFF5F5F5),

      // Menampilkan judul halaman sesuai status pembayaran.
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
          // Membatasi lebar bukti transaksi.
          constraints: const BoxConstraints(maxWidth: 600),

          child: ListView(
            padding: const EdgeInsets.all(22),
            children: [
              // Panel utama bukti pembayaran.
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.grey.shade200),
                ),

                child: Column(
                  children: [
                    // Menampilkan ikon sesuai status pembayaran.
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

                    // Menampilkan judul sesuai status pembayaran.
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

                    // Menampilkan keterangan sesuai status pembayaran.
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

                    // Menampilkan total pembayaran.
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

                    // Menampilkan nomor dan informasi transaksi.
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

                    // Menampilkan uang tunai dan kembalian jika tunai.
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

                    // Judul daftar produk yang dibeli.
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

                    // Menampilkan seluruh detail menu transaksi.
                    ...transaction.details.map((detail) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 13),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Menampilkan nama menu dan jumlah.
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

                            // Menampilkan subtotal setiap menu.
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

                    // Menampilkan total akhir transaksi.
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

              // Tombol untuk kembali ke halaman sebelumnya.
              SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: () {
                    // Kembali ke halaman kasir dan memberi tanda transaksi berhasil.
                    Navigator.pop(context, true);
                  },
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
