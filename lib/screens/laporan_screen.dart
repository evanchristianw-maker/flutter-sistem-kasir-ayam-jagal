import 'package:flutter/material.dart';

import '../models/user_model.dart';
import '../services/dashboard_service.dart';

class LaporanScreen extends StatefulWidget {
  final UserModel user;

  const LaporanScreen({super.key, required this.user});

  @override
  State<LaporanScreen> createState() => _LaporanScreenState();
}

class _LaporanScreenState extends State<LaporanScreen> {
  static const red = Color(0xFFCC0000);
  static const muted = Color(0xFF667085);
  static const dark = Color(0xFF101828);
  static const border = Color(0xFFEAECF0);

  final service = DashboardService();
  late Future<Map<String, dynamic>> data;

  static const tabs = [
    (Icons.home_outlined, Icons.home, 'Dashboard'),
    (Icons.grid_view_outlined, Icons.grid_view, 'Menu'),
    (Icons.pie_chart_outline, Icons.pie_chart, 'Penjualan'),
    (Icons.receipt_long_outlined, Icons.receipt_long, 'Keuangan'),
    (Icons.account_balance_outlined, Icons.account_balance, 'Rekening'),
  ];

  @override
  void initState() {
    super.initState();
    data = service.fetchDashboard();
  }

  // Mengambil ulang data laporan dari API.
  Future<void> refresh() async {
    final request = service.fetchDashboard();
    setState(() => data = request);
    try {
      await request;
    } catch (_) {}
  }

  // Navigasi antarhalaman.
  void navigateToTab(int index) {
    if (index == 2) return;

    if (index == 0) {
      Navigator.pop(context);
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Halaman ${tabs[index].$3} belum tersedia')),
    );
  }

  // Format angka menjadi Rupiah.
  String rupiah(dynamic value) {
    final number = (value as num?)?.toInt() ?? 0;
    final formatted = number.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+$)'),
      (m) => '${m[1]}.',
    );
    return 'Rp $formatted';
  }

  // Format tanggal transaksi.
  String formatDate(dynamic value) {
    final d = DateTime.tryParse(value?.toString() ?? '')?.toLocal();
    if (d == null) return '-';

    return '${d.day}/${d.month}/${d.year} '
        '${d.hour.toString().padLeft(2, '0')}:'
        '${d.minute.toString().padLeft(2, '0')}';
  }

  // Format tanggal grafik.
  String chartDate(dynamic value) {
    final d = DateTime.tryParse(value?.toString() ?? '');
    return d == null ? '-' : '${d.day}/${d.month}';
  }

  // Membuat teks dengan gaya konsisten.
  Text t(String value, double size, {Color? color, FontWeight? weight}) => Text(
    value,
    style: TextStyle(fontSize: size, color: color ?? dark, fontWeight: weight),
  );

  // Membuat kartu ringkasan.
  Widget summaryCard(
    String title,
    String value,
    IconData icon,
    Color iconColor,
    Color iconBg,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(height: 10),
            t(title, 10, color: muted),
            const SizedBox(height: 5),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: t(value, 17, weight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  // Membuat judul bagian laporan.
  Widget section(String title, String subtitle, Widget child) {
    return Padding(
      padding: const EdgeInsets.only(top: 21),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          t(title, 15, weight: FontWeight.bold),
          const SizedBox(height: 3),
          t(subtitle, 10, color: muted),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  // Grafik penjualan berdasarkan data API.
  Widget chart(List sales) {
    final points = sales.length > 7 ? sales.sublist(sales.length - 7) : sales;

    final values = points
        .map((e) => (e['total'] as num?)?.toDouble() ?? 0)
        .toList();

    final maxValue = values.isEmpty
        ? 0.0
        : values.reduce((a, b) => a > b ? a : b);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: border),
      ),
      child: points.isEmpty
          ? const Padding(
              padding: EdgeInsets.all(20),
              child: Center(child: Text('Belum ada data penjualan.')),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                t('Aktivitas Penjualan', 13, weight: FontWeight.w600),
                const SizedBox(height: 16),
                SizedBox(
                  height: 130,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (var i = 0; i < points.length; i++)
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              t(
                                '${(values[i] / 1000).round()} rb',
                                8,
                                color: muted,
                              ),
                              const SizedBox(height: 5),
                              Container(
                                height: maxValue == 0
                                    ? 4
                                    : (values[i] / maxValue * 85)
                                          .clamp(4, 85)
                                          .toDouble(),
                                width: 19,
                                decoration: BoxDecoration(
                                  color: i == points.length - 1
                                      ? red
                                      : const Color(0xFFFCA5A5),
                                  borderRadius: BorderRadius.circular(5),
                                ),
                              ),
                              const SizedBox(height: 6),
                              t(chartDate(points[i]['date']), 8, color: muted),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  // Menampilkan riwayat transaksi terbaru.
  Widget history(List transactions) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: border),
      ),
      child: transactions.isEmpty
          ? const Padding(
              padding: EdgeInsets.all(20),
              child: Center(child: Text('Belum ada transaksi.')),
            )
          : Column(
              children: [
                for (var i = 0; i < transactions.length; i++) ...[
                  ListTile(
                    dense: true,
                    leading: const CircleAvatar(
                      radius: 17,
                      backgroundColor: Color(0xFFFEE4E2),
                      child: Icon(
                        Icons.receipt_long_outlined,
                        color: red,
                        size: 19,
                      ),
                    ),
                    title: t(
                      transactions[i]['id']?.toString() ?? '-',
                      11,
                      weight: FontWeight.bold,
                    ),
                    subtitle: t(
                      formatDate(transactions[i]['created_at']),
                      9,
                      color: muted,
                    ),
                    trailing: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        t(
                          rupiah(transactions[i]['total']),
                          11,
                          weight: FontWeight.bold,
                        ),
                        const SizedBox(height: 3),
                        t(
                          transactions[i]['status'] == 'selesai'
                              ? 'Selesai'
                              : transactions[i]['status'] == 'dibatalkan'
                              ? 'Dibatalkan'
                              : 'Menunggu',
                          9,
                          color: transactions[i]['status'] == 'selesai'
                              ? const Color(0xFF027A48)
                              : const Color(0xFFB54708),
                          weight: FontWeight.w600,
                        ),
                      ],
                    ),
                  ),
                  if (i < transactions.length - 1)
                    const Divider(height: 1, color: border),
                ],
              ],
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        toolbarHeight: 62,
        backgroundColor: red,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            t(
              'Laporan Penjualan',
              16,
              color: Colors.white,
              weight: FontWeight.bold,
            ),
            t(
              'Ringkasan hasil penjualan Ayam Jagal.',
              10,
              color: Colors.white70,
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: FutureBuilder<Map<String, dynamic>>(
          future: data,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator(color: red));
            }

            if (snapshot.hasError) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.cloud_off_outlined,
                      size: 40,
                      color: muted,
                    ),
                    const SizedBox(height: 10),
                    const Text('Gagal memuat laporan penjualan.'),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: refresh,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: red,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              );
            }

            if (!snapshot.hasData) {
              return const Center(child: Text('Data laporan kosong.'));
            }

            final result = snapshot.data!;
            final summary = result['summary'] as Map<String, dynamic>;
            final totalSales = (summary['total_sales'] as num?) ?? 0;
            final transactionCount =
                (summary['transaction_count'] as num?) ?? 0;
            final average = transactionCount == 0
                ? 0
                : totalSales / transactionCount;

            final sales = (result['sales_chart'] as List?) ?? [];
            final transactions = (result['recent_transactions'] as List?) ?? [];

            return RefreshIndicator(
              onRefresh: refresh,
              color: red,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    t('Ringkasan Penjualan', 19, weight: FontWeight.bold),
                    const SizedBox(height: 4),
                    t(
                      'Informasi penjualan berdasarkan data transaksi.',
                      11,
                      color: muted,
                    ),
                    const SizedBox(height: 15),
                    Row(
                      children: [
                        summaryCard(
                          'Total Pendapatan',
                          rupiah(totalSales),
                          Icons.account_balance_wallet_outlined,
                          red,
                          const Color(0xFFFEE4E2),
                        ),
                        const SizedBox(width: 10),
                        summaryCard(
                          'Total Transaksi',
                          transactionCount.toInt().toString(),
                          Icons.receipt_long_outlined,
                          const Color(0xFFD97706),
                          const Color(0xFFFEF3C7),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: summaryCard(
                        'Rata-rata Transaksi',
                        rupiah(average),
                        Icons.trending_up,
                        const Color(0xFF027A48),
                        const Color(0xFFD1FADF),
                      ),
                    ),
                    section(
                      'Grafik Penjualan',
                      'Pergerakan penjualan berdasarkan tanggal.',
                      chart(sales),
                    ),
                    section(
                      'Riwayat Penjualan',
                      'Daftar lima transaksi terbaru.',
                      history(transactions),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 2,
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFFEE4E2),
        onDestinationSelected: navigateToTab,
        destinations: [
          for (final e in tabs)
            NavigationDestination(
              icon: Icon(e.$1),
              selectedIcon: Icon(e.$2, color: red),
              label: e.$3,
            ),
        ],
      ),
    );
  }
}
