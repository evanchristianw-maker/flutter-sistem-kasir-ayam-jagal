import 'package:flutter/material.dart';

import '../config/api_config.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import 'dashboard_screen.dart';
import 'laporan_keuangan_screen.dart';
import '../models/user_model.dart';

class RekeningScreen extends StatefulWidget {
  final UserModel user;

  const RekeningScreen({
    super.key,
    required this.user,
  });

  @override
  State<RekeningScreen> createState() => _RekeningScreenState();
}

class _RekeningScreenState extends State<RekeningScreen> {
  final api = ApiService();

  List rekening = [];
  bool loading = true;
  String? error;

  static const red = Color(0xFFCC0000);
  static const dark = Color(0xFF101828);
  static const muted = Color(0xFF667085);
  static const border = Color(0xFFEAECF0);
  static const background = Color(0xFFF8F9FA);

  // Daftar menu navigasi utama.
  static const tabs = [
    (Icons.home_outlined, Icons.home, 'Dashboard'),
    (Icons.grid_view_outlined, Icons.grid_view_rounded, 'Menu'),
    (Icons.pie_chart_outline, Icons.pie_chart, 'Penjualan'),
    (Icons.receipt_long_outlined, Icons.receipt_long, 'Keuangan'),
    (Icons.account_balance_outlined, Icons.account_balance, 'Rekening'),
  ];

  Future<String?> get token => AuthService().getToken();

  @override
  void initState() {
    super.initState();
    loadData();
  }

  // Mengambil daftar rekening bank dari API.
  Future<void> loadData() async {
    if (!mounted) return;

    setState(() {
      loading = true;
      error = null;
    });

    try {
      final result = await api.get(
        ApiConfig.adminRekeningBank,
        token: await token,
      );

      if (result['success'] != true) {
        throw Exception(
          result['message'] ?? 'Gagal mengambil rekening.',
        );
      }

      if (!mounted) return;

      setState(() {
        rekening = List.from(result['data'] ?? []);
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  // Mengatur navigasi bawah antarhalaman.
  void navigateToTab(int index) {
    // Tetap berada di halaman Rekening.
    if (index == 4) return;

    // Berpindah ke halaman Laporan Keuangan.
    if (index == 3) {
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
          pageBuilder: (context, animation, secondaryAnimation) => LaporanKeuanganScreen(
            user: widget.user,
          ),
        ),
      );
      return;
    }

    // Berpindah ke Dashboard, Menu, atau Penjualan.
    if (index >= 0 && index <= 2) {
      Navigator.pushAndRemoveUntil(
        context,
        PageRouteBuilder(
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
          pageBuilder: (context, animation, secondaryAnimation) => DashboardScreen(
            user: widget.user,
            initialSelectedIndex: index,
          ),
        ),
        (route) => false,
      );
    }
  }

  // Menampilkan dialog tambah atau edit rekening.
  Future<void> formRekening({Map<String, dynamic>? item}) async {
    final bank = TextEditingController(
      text: item?['nama_bank']?.toString() ?? '',
    );

    final nomor = TextEditingController(
      text: item?['nomor_rekening']?.toString() ?? '',
    );

    final nama = TextEditingController(
      text: item?['atas_nama']?.toString() ?? '',
    );

    final formKey = GlobalKey<FormState>();

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        title: Text(
          item == null ? 'Tambah Rekening' : 'Edit Rekening',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: bank,
                  decoration: inputDecoration(
                    'Nama Bank',
                    Icons.account_balance_outlined,
                  ),
                  validator: (v) =>
                      v == null || v.trim().isEmpty
                          ? 'Nama bank wajib diisi'
                          : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: nomor,
                  keyboardType: TextInputType.number,
                  decoration: inputDecoration(
                    'Nomor Rekening',
                    Icons.credit_card_outlined,
                  ),
                  validator: (v) =>
                      v == null || v.trim().isEmpty
                          ? 'Nomor rekening wajib diisi'
                          : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: nama,
                  decoration: inputDecoration(
                    'Atas Nama',
                    Icons.person_outline,
                  ),
                  validator: (v) =>
                      v == null || v.trim().isEmpty
                          ? 'Nama pemilik wajib diisi'
                          : null,
                ),
              ],
            ),
          ),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text(
              'Batal',
              style: TextStyle(color: muted),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;

              Navigator.pop(dialogContext, {
                'nama_bank': bank.text.trim(),
                'nomor_rekening': nomor.text.trim(),
                'atas_nama': nama.text.trim(),
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9),
              ),
            ),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    bank.dispose();
    nomor.dispose();
    nama.dispose();

    if (result == null) return;

    try {
      final authToken = await token;

      if (item == null) {
        await api.post(
          ApiConfig.adminRekeningBank,
          body: result,
          token: authToken,
        );
      } else {
        await api.put(
          '${ApiConfig.adminRekeningBank}/${item['id']}',
          body: result,
          token: authToken,
        );
      }

      if (!mounted) return;

      showMessage(
        item == null
            ? 'Rekening berhasil ditambahkan.'
            : 'Rekening berhasil diperbarui.',
      );

      await loadData();
    } catch (e) {
      if (!mounted) return;
      showMessage(e.toString());
    }
  }

  // Mengatur tampilan input pada formulir.
  InputDecoration inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, size: 20),
      filled: true,
      fillColor: background,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: red),
      ),
    );
  }

  // Mengubah status aktif rekening.
  Future<void> toggleStatus(Map<String, dynamic> item) async {
    try {
      await api.patch(
        '${ApiConfig.adminRekeningBank}/${item['id']}/status',
        token: await token,
      );

      if (!mounted) return;

      showMessage('Status rekening berhasil diperbarui.');
      await loadData();
    } catch (e) {
      if (!mounted) return;
      showMessage(e.toString());
    }
  }

  // Menghapus rekening setelah konfirmasi.
  Future<void> deleteRekening(Map<String, dynamic> item) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        title: const Text(
          'Hapus Rekening',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Yakin ingin menghapus rekening ${item['nama_bank']}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text(
              'Batal',
              style: TextStyle(color: muted),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await api.delete(
        '${ApiConfig.adminRekeningBank}/${item['id']}',
        token: await token,
      );

      if (!mounted) return;

      showMessage('Rekening berhasil dihapus.');
      await loadData();
    } catch (e) {
      if (!mounted) return;
      showMessage(e.toString());
    }
  }

  // Memeriksa status aktif rekening.
  bool isActive(dynamic value) =>
      value == true || value == 1 || value == '1';

  // Menampilkan notifikasi.
  void showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  // Membuat teks dengan gaya konsisten.
  Widget text(
    String value,
    double size, {
    Color color = dark,
    FontWeight weight = FontWeight.normal,
  }) {
    return Text(
      value,
      style: TextStyle(
        fontSize: size,
        color: color,
        fontWeight: weight,
      ),
    );
  }

  // Membuat kartu rekening bank.
  Widget rekeningCard(Map<String, dynamic> item) {
    final active = isActive(item['status_aktif']);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEE4E2),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.account_balance,
                  color: red,
                  size: 23,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    text(
                      item['nama_bank']?.toString() ?? '-',
                      14,
                      weight: FontWeight.bold,
                    ),
                    const SizedBox(height: 4),
                    text(
                      'Rekening Bank',
                      10,
                      color: muted,
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: active
                      ? const Color(0xFFECFDF3)
                      : const Color(0xFFF2F4F7),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: text(
                  active ? 'Aktif' : 'Nonaktif',
                  10,
                  color: active
                      ? const Color(0xFF027A48)
                      : muted,
                  weight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: border, height: 1),
          const SizedBox(height: 13),
          text('Nomor Rekening', 10, color: muted),
          const SizedBox(height: 5),
          text(
            item['nomor_rekening']?.toString() ?? '-',
            14,
            weight: FontWeight.bold,
          ),
          const SizedBox(height: 12),
          text('Atas Nama', 10, color: muted),
          const SizedBox(height: 5),
          text(
            item['atas_nama']?.toString() ?? '-',
            12,
            weight: FontWeight.w600,
          ),
          const SizedBox(height: 14),
          const Divider(color: border, height: 1),
          const SizedBox(height: 5),
          Row(
            children: [
              Expanded(
                child: TextButton.icon(
                  onPressed: () => toggleStatus(item),
                  icon: Icon(
                    active ? Icons.toggle_off : Icons.toggle_on,
                    size: 20,
                  ),
                  label: Text(
                    active ? 'Nonaktifkan' : 'Aktifkan',
                    style: const TextStyle(fontSize: 11),
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor:
                        active ? muted : const Color(0xFF027A48),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Edit rekening',
                onPressed: () => formRekening(item: item),
                icon: const Icon(
                  Icons.edit_outlined,
                  color: Color(0xFF1570EF),
                  size: 20,
                ),
              ),
              IconButton(
                tooltip: 'Hapus rekening',
                onPressed: () => deleteRekening(item),
                icon: const Icon(
                  Icons.delete_outline,
                  color: red,
                  size: 20,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Menampilkan kondisi ketika belum ada rekening.
  Widget emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFFFEE4E2),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(
                Icons.account_balance_outlined,
                color: red,
                size: 38,
              ),
            ),
            const SizedBox(height: 15),
            text(
              'Belum Ada Rekening Bank',
              15,
              weight: FontWeight.bold,
            ),
            const SizedBox(height: 6),
            text(
              'Tambahkan rekening bank untuk mendukung transaksi usaha.',
              11,
              color: muted,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => formRekening(),
              icon: const Icon(Icons.add),
              label: const Text('Tambah Rekening'),
              style: ElevatedButton.styleFrom(
                backgroundColor: red,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,

      // Header halaman rekening bank.
      appBar: AppBar(
        toolbarHeight: 68,
        backgroundColor: red,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Rekening Bank',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Kelola rekening bank UMKM Ayam Jagal.',
              style: TextStyle(
                fontSize: 10,
                color: Colors.white.withValues(alpha: 0.85),
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: loadData,
            tooltip: 'Muat ulang',
            icon: const Icon(Icons.refresh),
          ),
          const SizedBox(width: 5),
        ],
      ),

      // Tombol tambah rekening.
      floatingActionButton: loading || error != null || rekening.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: () => formRekening(),
              backgroundColor: red,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text('Tambah Rekening'),
            ),

      // Konten utama halaman rekening.
      body: loading
          ? const Center(
              child: CircularProgressIndicator(color: red),
            )
          : error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.cloud_off_outlined,
                          color: muted,
                          size: 42,
                        ),
                        const SizedBox(height: 12),
                        text(
                          'Gagal Memuat Rekening',
                          15,
                          weight: FontWeight.bold,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          error!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 11,
                            color: muted,
                          ),
                        ),
                        const SizedBox(height: 15),
                        ElevatedButton.icon(
                          onPressed: loadData,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Coba Lagi'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: red,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: loadData,
                  color: red,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 18, 16, 100),
                    children: [
                      text(
                        'Daftar Rekening',
                        19,
                        weight: FontWeight.bold,
                      ),
                      const SizedBox(height: 5),
                      text(
                        'Informasi rekening bank yang digunakan dalam transaksi.',
                        11,
                        color: muted,
                      ),
                      const SizedBox(height: 17),

                      if (rekening.isEmpty)
                        SizedBox(
                          height: 350,
                          child: emptyState(),
                        )
                      else ...[
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: border),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFEE4E2),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.account_balance_outlined,
                                  color: red,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    text(
                                      'Total Rekening',
                                      11,
                                      color: muted,
                                    ),
                                    const SizedBox(height: 4),
                                    text(
                                      rekening.length.toString(),
                                      19,
                                      weight: FontWeight.bold,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        for (final rekeningItem in rekening)
                          rekeningCard(
                            Map<String, dynamic>.from(rekeningItem),
                          ),
                      ],
                    ],
                  ),
                ),

      // Navigasi utama aplikasi.
      bottomNavigationBar: NavigationBar(
        selectedIndex: 4,
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFFEE4E2),
        elevation: 3,
        onDestinationSelected: navigateToTab,
        destinations: [
          for (final item in tabs)
            NavigationDestination(
              icon: Icon(item.$1),
              selectedIcon: Icon(item.$2, color: red),
              label: item.$3,
            ),
        ],
      ),
    );
  }
}
