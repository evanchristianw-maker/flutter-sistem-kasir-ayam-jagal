import 'package:flutter/material.dart';

import '../config/app_routes.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/dashboard_service.dart';
import 'laporan_screen.dart';
import 'kelola_menu_screen.dart';
import 'laporan_keuangan_screen.dart';
import 'rekening_screen.dart';


class DashboardScreen extends StatefulWidget {
  final UserModel user;
  final int initialSelectedIndex;

  const DashboardScreen({
    super.key,
    required this.user,
    this.initialSelectedIndex = 0,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  static const red = Color(0xFFCC0000);
  static const muted = Color(0xFF667085);
  static const dark = Color(0xFF101828);
  static const border = Color(0xFFEAECF0);

  final service = DashboardService();
  late Future<Map<String, dynamic>> data;

  // Menyimpan tab aktif pada navigasi bawah.
  late int selectedIndex;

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
    selectedIndex = widget.initialSelectedIndex;
    data = service.fetchDashboard();
  }

  // Memuat ulang data dari API.
  Future<void> refresh() async {
    final request = service.fetchDashboard();
    setState(() => data = request);
    try {
      await request;
    } catch (_) {}
  }

  // Menampilkan konfirmasi sebelum Admin keluar.
  Future<void> confirmLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Konfirmasi Logout'),
        content: const Text('Apakah kamu yakin ingin keluar dari akun Admin?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Ya, Logout'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    // Mengakhiri sesi dan menghapus token login.
    try {
      await AuthService().logout();
    } catch (_) {
      // Sesi lokal tetap dihapus oleh AuthService.
    }

    if (!mounted) return;

    // Kembali ke Login dan menghapus riwayat navigasi.
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.login,
      (route) => false,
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

  // Format tanggal lengkap.
  String get date {
    final n = DateTime.now();
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    return '${n.day} ${months[n.month - 1]} ${n.year}';
  }

  // Format tanggal transaksi.
  String formatDate(dynamic value) {
    final d = DateTime.tryParse(value?.toString() ?? '')?.toLocal();
    if (d == null) return '-';

    return '${d.day}/${d.month}/${d.year} '
        '${d.hour.toString().padLeft(2, '0')}:'
        '${d.minute.toString().padLeft(2, '0')}';
  }

  // Format tanggal pada grafik.
  String chartDate(dynamic value) {
    final d = DateTime.tryParse(value?.toString() ?? '');
    return d == null ? '-' : '${d.day}/${d.month}';
  }

  // Membuat teks dengan gaya yang konsisten.
  Text t(String s, double size, {Color? color, FontWeight? w}) => Text(
    s,
    style: TextStyle(fontSize: size, color: color ?? dark, fontWeight: w),
  );

  // Membuat kartu putih.
  Widget card(Widget child, {double pad = 12}) => Container(
    width: double.infinity,
    padding: EdgeInsets.all(pad),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(13),
      border: Border.all(color: border),
    ),
    child: child,
  );

  // Judul dan isi setiap bagian dashboard.
  Widget section(String title, String sub, Widget child) => Padding(
    padding: const EdgeInsets.only(top: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        t(title, 15, w: FontWeight.bold),
        const SizedBox(height: 2),
        t(sub, 10, color: muted),
        const SizedBox(height: 10),
        child,
      ],
    ),
  );

  // Kartu ringkasan penjualan dan transaksi.
  Widget summary(
    String title,
    String value,
    IconData icon,
    Color color,
    Color bg,
  ) => Expanded(
    child: card(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 19),
          ),
          const SizedBox(height: 9),
          t(title, 10, color: muted),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: t(value, 17, w: FontWeight.bold),
          ),
          t('Data aktual', 9, color: muted),
        ],
      ),
    ),
  );

  // Popup profil Admin dan tombol Logout.
  Widget profileMenu() => PopupMenuButton<String>(
    tooltip: 'Profil Admin',
    icon: const CircleAvatar(
      radius: 17,
      backgroundColor: Colors.white,
      child: Icon(Icons.person, color: red, size: 21),
    ),
    onSelected: (value) {
      if (value == 'logout') confirmLogout();
    },
    itemBuilder: (context) => [
      PopupMenuItem<String>(
        enabled: false,
        height: 65,
        child: Row(
          children: [
            const CircleAvatar(
              backgroundColor: Color(0xFFFEE4E2),
              child: Icon(Icons.person, color: red),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.user.namaLengkap,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: dark,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  const Text(
                    'Administrator',
                    style: TextStyle(color: muted, fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      const PopupMenuDivider(),
      const PopupMenuItem<String>(
        value: 'logout',
        child: Row(
          children: [
            Icon(Icons.logout, color: red, size: 20),
            SizedBox(width: 10),
            Text(
              'Logout',
              style: TextStyle(color: red, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    ],
  );

  // Mengatur navigasi berdasarkan menu yang dipilih Admin.
  void navigateToTab(int index) {
    // Dashboard, Menu, dan Penjualan menggunakan tab utama.
    if (index >= 0 && index <= 2) {
      if (selectedIndex == index) return;

      setState(() {
        selectedIndex = index;
      });
      return;
    }

    // Membuka laporan keuangan.
    if (index == 3) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => LaporanKeuanganScreen(
            user: widget.user,
          ),
        ),
      );
      return;
    }

    // Membuka pengelolaan rekening bank.
    if (index == 4) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => RekeningScreen(
            user: widget.user,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        toolbarHeight: 62,
        backgroundColor: red,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.storefront, color: red, size: 22),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  t('AYAM JAGAL', 14, color: Colors.white, w: FontWeight.bold),
                  t(
                    w > 620 ? 'Point of Sale System' : date,
                    10,
                    color: Colors.white70,
                  ),
                ],
              ),
            ),
            if (w >= 380)
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 110),
                child: Text(
                  widget.user.namaLengkap,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11),
                ),
              ),
          ],
        ),
        actions: [profileMenu(), const SizedBox(width: 8)],
      ),
      body: SafeArea(
        child: selectedIndex == 1
            ? KelolaMenuScreen(user: widget.user)
            : selectedIndex == 2
            ? LaporanScreen(user: widget.user)
            : FutureBuilder<Map<String, dynamic>>(
                future: data,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: red),
                    );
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
                          const Text('Gagal memuat dashboard.'),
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
                    return const Center(child: Text('Data dashboard kosong.'));
                  }

                  final result = snapshot.data!;
                  final summaryData = result['summary'] as Map<String, dynamic>;
                  final sales = (result['sales_chart'] as List?) ?? [];
                  final transactions =
                      (result['recent_transactions'] as List?) ?? [];

                  return RefreshIndicator(
                    onRefresh: refresh,
                    color: red,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    t(
                                      'Dashboard Admin',
                                      20,
                                      w: FontWeight.bold,
                                    ),
                                    t(
                                      'Pantau aktivitas penjualan Ayam Jagal.',
                                      11,
                                      color: muted,
                                    ),
                                  ],
                                ),
                              ),
                              if (w > 620) t(date, 11, color: muted),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              summary(
                                'Total Penjualan',
                                rupiah(summaryData['total_sales']),
                                Icons.account_balance_wallet_outlined,
                                red,
                                const Color(0xFFFEE4E2),
                              ),
                              const SizedBox(width: 10),
                              summary(
                                'Transaksi',
                                '${summaryData['transaction_count'] ?? 0}',
                                Icons.receipt_long_outlined,
                                const Color(0xFFD97706),
                                const Color(0xFFFEF3C7),
                              ),
                            ],
                          ),
                          section(
                            'Grafik Penjualan',
                            'Data penjualan berdasarkan tanggal transaksi.',
                            chart(sales),
                          ),
                          section(
                            'Riwayat Transaksi',
                            'Aktivitas transaksi terbaru.',
                            history(transactions),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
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

  // Grafik penjualan dari data API.
  Widget chart(List data) {
    final points = data.length > 7 ? data.sublist(data.length - 7) : data;

    final values = points
        .map((e) => (e['total'] as num?)?.toDouble() ?? 0)
        .toList();

    final maxValue = values.isEmpty
        ? 0.0
        : values.reduce((a, b) => a > b ? a : b);

    return card(
      pad: 14,
      points.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(12),
                child: Text('Belum ada data penjualan.'),
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                t('Aktivitas Penjualan', 13, w: FontWeight.w600),
                const SizedBox(height: 14),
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
                              const SizedBox(height: 4),
                              Container(
                                height: maxValue == 0
                                    ? 4
                                    : (values[i] / maxValue * 85)
                                          .clamp(4, 85)
                                          .toDouble(),
                                width: 18,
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

  // Riwayat transaksi dari database.
  Widget history(List transactions) => card(
    pad: 0,
    transactions.isEmpty
        ? const Padding(
            padding: EdgeInsets.all(20),
            child: Center(child: Text('Belum ada transaksi.')),
          )
        : Column(
            children: [
              for (var i = 0; i < transactions.length; i++) ...[
                ListTile(
                  dense: true,
                  leading: const Icon(
                    Icons.receipt_long_outlined,
                    color: red,
                    size: 21,
                  ),
                  title: t(
                    transactions[i]['id']?.toString() ?? '-',
                    11,
                    w: FontWeight.bold,
                  ),
                  subtitle: t(
                    formatDate(transactions[i]['created_at']),
                    9,
                    color: muted,
                  ),
                  trailing: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      t(
                        rupiah(transactions[i]['total']),
                        11,
                        w: FontWeight.bold,
                      ),
                      t(
                        transactions[i]['status'] == 'selesai'
                            ? 'Selesai'
                            : transactions[i]['status'] == 'dibatalkan'
                            ? 'Dibatalkan'
                            : 'Menunggu',
                        9,
                        w: FontWeight.w600,
                        color: transactions[i]['status'] == 'selesai'
                            ? const Color(0xFF027A48)
                            : const Color(0xFFB54708),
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
