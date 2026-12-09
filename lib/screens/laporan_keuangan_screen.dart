import 'package:flutter/material.dart';

import '../config/api_config.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import 'dashboard_screen.dart';
import 'rekening_screen.dart';


class LaporanKeuanganScreen extends StatefulWidget {
  final UserModel user;

  const LaporanKeuanganScreen({
    super.key,
    required this.user,
  });

  @override
  State<LaporanKeuanganScreen> createState() =>
      _LaporanKeuanganScreenState();
}

class _LaporanKeuanganScreenState extends State<LaporanKeuanganScreen> {
  final api = ApiService();

  String period = '7d';
  bool loading = true;
  String? error;

  Map<String, dynamic> data = {};

  static const red = Color(0xFFCC0000);
  static const dark = Color(0xFF101828);
  static const muted = Color(0xFF667085);
  static const border = Color(0xFFEAECF0);
  static const background = Color(0xFFF8F9FA);

  static const tabs = [
    (Icons.home_outlined, Icons.home, 'Dashboard'),
    (Icons.grid_view_outlined, Icons.grid_view_rounded, 'Menu'),
    (Icons.pie_chart_outline, Icons.pie_chart, 'Penjualan'),
    (Icons.receipt_long_outlined, Icons.receipt_long, 'Keuangan'),
    (Icons.account_balance_outlined, Icons.account_balance, 'Rekening'),
  ];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  // Mengambil data laporan keuangan dari API.
  Future<void> loadData() async {
    if (mounted) {
      setState(() {
        loading = true;
        error = null;
      });
    }

    try {
      final token = await AuthService().getToken();

      final result = await api.get(
        '${ApiConfig.laporanKeuangan}?period=$period',
        token: token,
      );

      if (result['success'] != true) {
        throw Exception(result['message'] ?? 'Gagal mengambil laporan.');
      }

      if (!mounted) return;

      setState(() {
        data = Map<String, dynamic>.from(result['data'] ?? {});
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

  // Mengubah angka menjadi format Rupiah.
  String rupiah(dynamic value) {
    final number = (value as num?)?.toInt() ?? 0;

    final formatted = number.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (m) => '.',
    );

    return 'Rp $formatted';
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

  // Mengatur navigasi bawah antarhalaman.
  void navigateToTab(int index) {
    // Tetap berada di halaman Keuangan.
    if (index == 3) return;

    // Berpindah ke halaman Rekening.
    if (index == 4) {
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
          pageBuilder: (context, animation, secondaryAnimation) => RekeningScreen(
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

  // Membuat kartu ringkasan keuangan.
  Widget summaryCard(
    String title,
    dynamic amount,
    IconData icon,
    Color color,
    Color iconBackground,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconBackground,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 19),
            ),
            const SizedBox(height: 11),
            text(title, 10, color: muted),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: text(
                rupiah(amount),
                15,
                weight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Membuat judul bagian laporan.
  Widget sectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        text(title, 16, weight: FontWeight.bold),
        const SizedBox(height: 4),
        text(subtitle, 11, color: muted),
      ],
    );
  }

  // Membuat kartu rincian kategori.
  Widget breakdownCard(List breakdown) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: breakdown.isEmpty
          ? const Padding(
              padding: EdgeInsets.all(22),
              child: Center(
                child: Text('Belum ada rincian keuangan.'),
              ),
            )
          : Column(
              children: [
                for (int i = 0; i < breakdown.length; i++) ...[
                  Builder(
                    builder: (context) {
                      final row = breakdown[i] as Map<String, dynamic>;
                      final income = row['type'] == 'income';

                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 3,
                        ),
                        leading: Container(
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            color: income
                                ? const Color(0xFFECFDF3)
                                : const Color(0xFFFEF3F2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            income
                                ? Icons.trending_up
                                : Icons.trending_down,
                            color: income
                                ? const Color(0xFF027A48)
                                : red,
                            size: 20,
                          ),
                        ),
                        title: text(
                          row['category']?.toString() ?? '-',
                          12,
                          weight: FontWeight.w600,
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: text(
                            income ? 'Pemasukan' : 'Pengeluaran',
                            10,
                            color: muted,
                          ),
                        ),
                        trailing: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: text(
                            rupiah(row['amount']),
                            12,
                            color: income
                                ? const Color(0xFF027A48)
                                : red,
                            weight: FontWeight.bold,
                          ),
                        ),
                      );
                    },
                  ),
                  if (i < breakdown.length - 1)
                    const Divider(height: 1, color: border),
                ],
              ],
            ),
    );
  }

  // Membuat kartu riwayat transaksi.
  Widget transactionHistory(List transactions) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: transactions.isEmpty
          ? const Padding(
              padding: EdgeInsets.all(22),
              child: Center(
                child: Text('Belum ada transaksi keuangan.'),
              ),
            )
          : Column(
              children: [
                for (int i = 0; i < transactions.length; i++) ...[
                  Builder(
                    builder: (context) {
                      final row = transactions[i] as Map<String, dynamic>;
                      final income = row['type'] == 'income';

                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 5,
                        ),
                        leading: CircleAvatar(
                          radius: 20,
                          backgroundColor: income
                              ? const Color(0xFFECFDF3)
                              : const Color(0xFFFEF3F2),
                          child: Icon(
                            income
                                ? Icons.arrow_downward
                                : Icons.arrow_upward,
                            color: income
                                ? const Color(0xFF027A48)
                                : red,
                            size: 19,
                          ),
                        ),
                        title: text(
                          row['description']?.toString() ?? '-',
                          12,
                          weight: FontWeight.w600,
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 5),
                          child: text(
                            '${row['category'] ?? '-'} • ${row['date'] ?? '-'}',
                            10,
                            color: muted,
                          ),
                        ),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: text(
                                  '${income ? '+' : '-'}${rupiah(row['amount'])}',
                                  11,
                                  color: income
                                      ? const Color(0xFF027A48)
                                      : red,
                                  weight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            text(
                              income ? 'Pemasukan' : 'Pengeluaran',
                              9,
                              color: muted,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  if (i < transactions.length - 1)
                    const Divider(height: 1, color: border),
                ],
              ],
            ),
    );
  }

  // Membuat pilihan periode laporan.
  Widget periodFilter() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          text('Periode Laporan', 13, weight: FontWeight.w600),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            initialValue: period,
            isExpanded: true,
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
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
            ),
            items: const [
              DropdownMenuItem(
                value: '7d',
                child: Text('7 Hari Terakhir'),
              ),
              DropdownMenuItem(
                value: '30d',
                child: Text('30 Hari Terakhir'),
              ),
              DropdownMenuItem(
                value: '12m',
                child: Text('12 Bulan Terakhir'),
              ),
            ],
            onChanged: (value) {
              if (value == null) return;

              setState(() {
                period = value;
              });

              loadData();
            },
          ),
        ],
      ),
    );
  }

  // Menampilkan seluruh isi laporan keuangan.
  Widget reportContent() {
    final summaryData =
        data['summary'] as Map<String, dynamic>? ?? {};

    final transactions = data['transactions'] as List? ?? [];
    final breakdown = data['breakdown'] as List? ?? [];

    return RefreshIndicator(
      onRefresh: loadData,
      color: red,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
        children: [
          text('Ringkasan Keuangan', 19, weight: FontWeight.bold),
          const SizedBox(height: 5),
          text(
            'Pantau pemasukan, pengeluaran, dan laba usaha.',
            11,
            color: muted,
          ),

          const SizedBox(height: 17),

          periodFilter(),

          const SizedBox(height: 16),

          Row(
            children: [
              summaryCard(
                'Pemasukan',
                summaryData['total_income'],
                Icons.trending_up,
                const Color(0xFF027A48),
                const Color(0xFFECFDF3),
              ),
              const SizedBox(width: 9),
              summaryCard(
                'Pengeluaran',
                summaryData['total_expense'],
                Icons.trending_down,
                red,
                const Color(0xFFFEF3F2),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: border),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF8FF),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(
                    Icons.account_balance_wallet_outlined,
                    color: Color(0xFF1570EF),
                    size: 23,
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      text('Laba Bersih', 11, color: muted),
                      const SizedBox(height: 5),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: text(
                          rupiah(summaryData['net_profit']),
                          20,
                          weight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          sectionTitle(
            'Rincian Kategori',
            'Ringkasan pemasukan dan pengeluaran berdasarkan kategori.',
          ),

          const SizedBox(height: 11),

          breakdownCard(breakdown),

          const SizedBox(height: 24),

          sectionTitle(
            'Riwayat Keuangan',
            'Daftar transaksi berdasarkan periode yang dipilih.',
          ),

          const SizedBox(height: 11),

          transactionHistory(transactions),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,

      // Header halaman laporan keuangan.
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
              'Laporan Keuangan',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              'Ringkasan kondisi keuangan Ayam Jagal.',
              style: TextStyle(
                fontSize: 10,
                color: Colors.white.withValues(alpha: 0.85),
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
      ),

      // Menampilkan loading, error, atau data laporan.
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
                          size: 45,
                          color: muted,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Gagal memuat laporan keuangan.',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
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
              : reportContent(),

      // Navigasi utama aplikasi.
      bottomNavigationBar: NavigationBar(
        selectedIndex: 3,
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
