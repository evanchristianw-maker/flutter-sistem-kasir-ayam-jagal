import 'package:flutter/material.dart';

import '../config/api_config.dart';
import '../models/menu_model.dart';
import '../models/transaction_model.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import 'pembayaran_berhasil_screen.dart';

class KonfirmasiPembayaranScreen extends StatefulWidget {
  // Menyimpan daftar menu dan jumlah pesanan dari halaman transaksi.
  final Map<MenuModel, int> cart;

  const KonfirmasiPembayaranScreen({super.key, required this.cart});

  @override
  State<KonfirmasiPembayaranScreen> createState() =>
      _KonfirmasiPembayaranScreenState();
}

class _KonfirmasiPembayaranScreenState
    extends State<KonfirmasiPembayaranScreen> {
  // Menentukan warna utama halaman.
  static const Color primaryRed = Color(0xFFCE0000);

  // Menyiapkan service untuk komunikasi dengan Laravel.
  final ApiService _apiService = ApiService();
  final AuthService _authService = AuthService();

  // Mengelola input uang tunai dari kasir.
  final TextEditingController _uangController = TextEditingController();

  // Menyimpan metode pembayaran yang dipilih.
  String _metodePembayaran = 'tunai';

  // Menyimpan ID rekening bank yang dipilih.
  int? _selectedBankId;

  // Menyimpan daftar rekening bank dari Laravel.
  List<Map<String, dynamic>> _rekeningBanks = [];

  // Menandai proses pengiriman transaksi.
  bool _isLoading = false;

  // Menandai proses pengambilan rekening bank.
  bool _isLoadingBanks = false;

  // Menyimpan pesan error rekening bank.
  String? _bankError;

  @override
  void initState() {
    super.initState();

    // Mengambil daftar rekening jika diperlukan.
    _loadBankAccounts();
  }

  @override
  void dispose() {
    // Membersihkan controller ketika halaman ditutup.
    _uangController.dispose();
    super.dispose();
  }

  // Menghitung total harga seluruh menu yang dipilih.
  double get _totalHarga {
    double total = 0;

    widget.cart.forEach((menu, jumlah) {
      total += menu.price * jumlah;
    });

    return total;
  }

  // Menghitung total jumlah produk yang dipesan.
  int get _totalItem {
    return widget.cart.values.fold(0, (total, jumlah) => total + jumlah);
  }

  // Menghitung uang yang dimasukkan oleh kasir.
  double get _uangDibayarkan {
    return double.tryParse(_uangController.text) ?? 0;
  }

  // Menghitung kembalian secara otomatis.
  double get _kembalian {
    final hasil = _uangDibayarkan - _totalHarga;
    return hasil > 0 ? hasil : 0;
  }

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

  // Mengambil rekening bank aktif dari Laravel.
  Future<void> _loadBankAccounts() async {
    setState(() {
      _isLoadingBanks = true;
      _bankError = null;
    });

    try {
      final token = await _authService.getToken();

      if (token == null) {
        throw Exception('Sesi login tidak ditemukan.');
      }

      final response = await _apiService.get(
        ApiConfig.rekeningBank,
        token: token,
      );

      if (response['success'] != true) {
        throw Exception(
          response['message'] ?? 'Gagal mengambil rekening bank.',
        );
      }

      final List<dynamic> data = response['data'] ?? [];

      if (!mounted) return;

      setState(() {
        _rekeningBanks = data
            .map((item) => Map<String, dynamic>.from(item))
            .toList();

        _isLoadingBanks = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _bankError = error.toString().replaceFirst('Exception: ', '');
        _isLoadingBanks = false;
      });
    }
  }

  // Membuat pilihan metode pembayaran.
  Widget _buildPaymentMethod({
    required String value,
    required String title,
    required IconData icon,
  }) {
    final isSelected = _metodePembayaran == value;

    return Expanded(
      child: InkWell(
        // Mengubah metode pembayaran ketika dipilih.
        onTap: () {
          setState(() {
            _metodePembayaran = value;
          });
        },

        borderRadius: BorderRadius.circular(10),

        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 17, horizontal: 8),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFFFF1F1) : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? primaryRed : Colors.grey.shade300,
              width: isSelected ? 1.5 : 1,
            ),
          ),

          child: Column(
            children: [
              // Menampilkan ikon metode pembayaran.
              Icon(
                icon,
                color: isSelected ? primaryRed : Colors.black54,
                size: 27,
              ),

              const SizedBox(height: 8),

              // Menampilkan nama metode pembayaran.
              Text(
                title,
                style: TextStyle(
                  color: isSelected ? primaryRed : Colors.black87,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Menampilkan informasi sesuai metode pembayaran.
  Widget _buildPaymentForm() {
    if (_metodePembayaran == 'tunai') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Uang Dibayarkan',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),

          const SizedBox(height: 9),

          // Input nominal uang yang diterima kasir.
          TextField(
            controller: _uangController,
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              prefixText: 'Rp ',
              hintText: 'Masukkan nominal uang',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
              ),
            ),
          ),

          const SizedBox(height: 14),

          // Menampilkan informasi kembalian.
          _buildSummaryRow(
            'Kembalian',
            _formatRupiah(_kembalian),
            highlight: true,
          ),

          // Memberikan peringatan jika uang kurang.
          if (_uangDibayarkan < _totalHarga)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                'Uang yang dibayarkan belum mencukupi.',
                style: TextStyle(color: Colors.red, fontSize: 12),
              ),
            ),
        ],
      );
    }

    if (_metodePembayaran == 'qris') {
      return Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF7F7),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.red.shade100),
        ),
        child: const Row(
          children: [
            Icon(Icons.qr_code_2, color: primaryRed, size: 35),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Pembayaran menggunakan QRIS. Pastikan pembayaran telah diterima sebelum transaksi dikonfirmasi.',
                style: TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
      );
    }

    // Menampilkan pilihan rekening ketika transfer dipilih.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Pilih Rekening Tujuan',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),

        const SizedBox(height: 9),

        if (_isLoadingBanks)
          const Center(child: CircularProgressIndicator())
        else if (_bankError != null)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_bankError!, style: const TextStyle(color: Colors.red)),
              TextButton(
                onPressed: _loadBankAccounts,
                child: const Text('Coba Lagi'),
              ),
            ],
          )
        else if (_rekeningBanks.isEmpty)
          const Text(
            'Belum ada rekening bank aktif. Silakan hubungi Admin.',
            style: TextStyle(color: Colors.red, fontSize: 13),
          )
        else
          DropdownButtonFormField<int>(
            initialValue: _selectedBankId,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
              ),
            ),
            hint: const Text('Pilih rekening bank'),
            items: _rekeningBanks.map((bank) {
              return DropdownMenuItem<int>(
                value: bank['id'] as int,
                child: Text('${bank['nama_bank']} - ${bank['nomor_rekening']}'),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedBankId = value;
              });
            },
          ),
      ],
    );
  }

  // Membuat baris ringkasan pembayaran.
  Widget _buildSummaryRow(
    String label,
    String value, {
    bool highlight = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: highlight ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: highlight ? primaryRed : Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // Menampilkan peringatan sebelum membuat transaksi transfer.
  Future<void> _showTransferConfirmationDialog() async {
    final lanjutkan = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.orange),
              SizedBox(width: 10),
              Expanded(child: Text('Perhatian!')),
            ],
          ),
          content: const Text(
            'Harap pastikan pembayaran transfer telah diterima '
            'sebelum menyelesaikan pesanan. '
            'Periksa mutasi rekening atau bukti pembayaran pelanggan.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryRed,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Lanjutkan'),
            ),
          ],
        );
      },
    );

    // Membuat transaksi jika kasir memilih lanjutkan.
    if (lanjutkan == true && mounted) {
      await _submitTransaction();
    }
  }

  // Mengirim data transaksi ke backend Laravel.
  Future<void> _submitTransaction() async {
    // Memastikan ada pesanan yang akan dibayar.
    if (widget.cart.isEmpty) {
      return;
    }

    // Memastikan uang tunai mencukupi.
    if (_metodePembayaran == 'tunai' && _uangDibayarkan < _totalHarga) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Uang yang dibayarkan belum mencukupi.')),
      );
      return;
    }

    // Memastikan rekening dipilih untuk pembayaran transfer.
    if (_metodePembayaran == 'transfer') {
      if (_rekeningBanks.isEmpty || _selectedBankId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pilih rekening bank yang tersedia.')),
        );
        return;
      }
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Mengambil token autentikasi kasir.
      final token = await _authService.getToken();

      if (token == null) {
        throw Exception('Sesi login tidak ditemukan. Silakan login ulang.');
      }

      // Mengubah keranjang menjadi format yang diterima Laravel.
      final items = widget.cart.entries.map((entry) {
        return {'menu_id': entry.key.id, 'jumlah': entry.value};
      }).toList();

      // Menyusun data utama transaksi.
      final Map<String, dynamic> body = {
        'items': items,
        'metode_pembayaran': _metodePembayaran,
      };

      // Menambahkan nominal uang jika menggunakan pembayaran tunai.
      if (_metodePembayaran == 'tunai') {
        body['uang_dibayarkan'] = _uangDibayarkan;
      }

      // Menambahkan ID rekening jika menggunakan transfer.
      if (_metodePembayaran == 'transfer') {
        body['rekening_bank_id'] = _selectedBankId;
      }

      // Mengirim transaksi ke endpoint Laravel.
      final response = await _apiService.post(
        ApiConfig.transaksi,
        body: body,
        token: token,
      );

      // Memastikan Laravel mengembalikan data transaksi.
      if (response['data'] is! Map<String, dynamic>) {
        throw Exception('Data transaksi dari server tidak valid.');
      }

      // Mengubah respons Laravel menjadi TransactionModel.
      final transaction = TransactionModel.fromJson(
        response['data'] as Map<String, dynamic>,
      );

      if (!mounted) return;

      // Membuka halaman pembayaran berhasil setelah transaksi dibuat.
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => PembayaranBerhasilScreen(transaction: transaction),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      // Menampilkan pesan jika transaksi gagal dikirim.
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Transaksi gagal: ${error.toString().replaceFirst('Exception: ', '')}',
          ),
        ),
      );
    } finally {
      // Mengaktifkan kembali tombol setelah proses selesai.
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),

      // Menampilkan judul halaman konfirmasi.
      appBar: AppBar(
        title: const Text(
          'Konfirmasi Pembayaran',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: primaryRed,
        foregroundColor: Colors.white,
      ),

      body: Center(
        child: ConstrainedBox(
          // Membatasi lebar halaman agar nyaman dibaca.
          constraints: const BoxConstraints(maxWidth: 750),

          child: ListView(
            padding: const EdgeInsets.all(22),
            children: [
              // Panel ringkasan pesanan.
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Ringkasan Pesanan',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 18),

                    // Menampilkan seluruh menu yang akan dibayar.
                    ...widget.cart.entries.map((entry) {
                      final menu = entry.key;
                      final jumlah = entry.value;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 13),
                        child: Row(
                          children: [
                            Expanded(child: Text('${menu.name} x$jumlah')),
                            Text(
                              _formatRupiah(menu.price * jumlah),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),

                    const Divider(height: 25),

                    // Menampilkan jumlah seluruh item.
                    _buildSummaryRow('Jumlah item', '$_totalItem'),

                    const SizedBox(height: 12),

                    // Menampilkan total pembayaran.
                    _buildSummaryRow(
                      'Total pembayaran',
                      _formatRupiah(_totalHarga),
                      highlight: true,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Panel pemilihan metode pembayaran.
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Metode Pembayaran',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Menampilkan tiga pilihan metode pembayaran.
                    Row(
                      children: [
                        _buildPaymentMethod(
                          value: 'tunai',
                          title: 'Tunai',
                          icon: Icons.payments_outlined,
                        ),
                        const SizedBox(width: 10),
                        _buildPaymentMethod(
                          value: 'qris',
                          title: 'QRIS',
                          icon: Icons.qr_code_2,
                        ),
                        const SizedBox(width: 10),
                        _buildPaymentMethod(
                          value: 'transfer',
                          title: 'Transfer',
                          icon: Icons.account_balance_outlined,
                        ),
                      ],
                    ),

                    const SizedBox(height: 22),

                    // Menampilkan formulir sesuai metode yang dipilih.
                    _buildPaymentForm(),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              // Tombol untuk membuat transaksi di Laravel.
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading
                      ? null
                      : () {
                          if (_metodePembayaran == 'transfer') {
                            _showTransferConfirmationDialog();
                          } else {
                            _submitTransaction();
                          }
                        },
                  child: _isLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Konfirmasi Pembayaran',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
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

