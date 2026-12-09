import 'package:flutter/material.dart';

import '../models/menu_model.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../config/api_config.dart';
import 'konfirmasi_pembayaran_screen.dart';

class TransaksiScreen extends StatefulWidget {
  final UserModel user;

  const TransaksiScreen({super.key, required this.user});

  @override
  State<TransaksiScreen> createState() => _TransaksiScreenState();
}

class _TransaksiScreenState extends State<TransaksiScreen> {
  static const Color primaryRed = Color(0xFFCE0000);
  static const Color backgroundColor = Color(0xFFF5F5F5);

  final ApiService _apiService = ApiService();
  final AuthService _authService = AuthService();
  final TextEditingController _searchController = TextEditingController();

  List<MenuModel> _menus = [];
  final Map<int, int> _cart = {};

  bool _isLoading = true;
  String? _errorMessage;
  String _selectedCategory = 'Semua';

  @override
  void initState() {
    super.initState();
    _loadMenus();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Mengambil daftar menu dari Laravel API.
  Future<void> _loadMenus() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final token = await _authService.getToken();

      if (token == null) {
        throw Exception('Sesi login tidak ditemukan. Silakan login kembali.');
      }

      final response = await _apiService.get(ApiConfig.menu, token: token);

      if (response['success'] != true) {
        throw Exception(response['message'] ?? 'Gagal mengambil menu.');
      }

      final List<dynamic> data = response['data'] ?? [];

      final menus = data
          .map((item) => MenuModel.fromJson(item as Map<String, dynamic>))
          .toList();

      if (!mounted) return;

      setState(() {
        _menus = menus;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = error.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  // Daftar kategori berdasarkan data menu.
  List<String> get _categories {
    final categories = _menus
        .map((menu) => menu.category)
        .where((category) => category.isNotEmpty)
        .toSet()
        .toList();

    categories.sort();

    return ['Semua', ...categories];
  }

  // Menu yang ditampilkan berdasarkan pencarian dan kategori.
  List<MenuModel> get _filteredMenus {
    return _menus.where((menu) {
      final matchesCategory =
          _selectedCategory == 'Semua' || menu.category == _selectedCategory;

      final query = _searchController.text.toLowerCase();

      final matchesSearch = menu.name.toLowerCase().contains(query);

      return matchesCategory && matchesSearch;
    }).toList();
  }

  // Menghitung total harga keranjang.
  double get _totalPrice {
    double total = 0;

    for (final entry in _cart.entries) {
      final menu = _menus.firstWhere((item) => item.id == entry.key);

      total += menu.price * entry.value;
    }

    return total;
  }

  int get _totalItems {
    return _cart.values.fold(0, (total, quantity) => total + quantity);
  }

  // Format angka menjadi Rupiah.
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

  void _addToCart(MenuModel menu) {
    setState(() {
      _cart[menu.id] = (_cart[menu.id] ?? 0) + 1;
    });
  }

  void _decreaseQuantity(MenuModel menu) {
    setState(() {
      final quantity = _cart[menu.id] ?? 0;

      if (quantity <= 1) {
        _cart.remove(menu.id);
      } else {
        _cart[menu.id] = quantity - 1;
      }
    });
  }

  void _removeFromCart(MenuModel menu) {
    setState(() {
      _cart.remove(menu.id);
    });
  }

  // Membuat header merah dengan konten yang sejajar di tengah halaman.

  // Membuat header aplikasi dengan logo di kiri dan profil kasir di kanan.
  Widget _buildHeader() {
    return Container(
      // Menentukan tinggi header.
      height: 76,

      // Menggunakan warna merah utama aplikasi.
      color: primaryRed,

      // Memberikan jarak dari tepi kiri dan kanan layar.
      padding: const EdgeInsets.symmetric(horizontal: 28),

      // Menyusun seluruh elemen header secara horizontal.
      child: Row(
        children: [
          // Menampilkan logo Ayam Jagal dari aset lokal Flutter.
          Image.asset(
            'assets/images/logo_ayam_jagal.png',
            width: 48,
            height: 48,
            fit: BoxFit.contain,
          ),

          const SizedBox(width: 12),

          // Menampilkan nama dan identitas aplikasi.
          const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'AYAM JAGAL',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              Text(
                'POINT OF SALE SYSTEM',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 10,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),

          // Mengisi ruang kosong agar profil berada di ujung kanan.
          const Spacer(),

          // Menampilkan tombol notifikasi.
          IconButton(
            onPressed: () {
              // Aksi notifikasi dapat ditambahkan kemudian.
            },
            tooltip: 'Notifikasi',
            icon: const Icon(
              Icons.notifications_none,
              color: Colors.white,
              size: 26,
            ),
          ),

          const SizedBox(width: 12),

          // Menampilkan ikon profil kasir.
          const CircleAvatar(
            radius: 19,
            backgroundColor: Colors.white,
            child: Icon(Icons.person, color: primaryRed, size: 23),
          ),

          const SizedBox(width: 10),

          // Menampilkan nama kasir yang sedang login.
          Text(
            widget.user.namaLengkap,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),

          const SizedBox(width: 8),
        ],
      ),
    );
  }

  // Bagian judul dan pencarian menu.
  Widget _buildMenuHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Daftar Menu',
          style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 5),
        Text(
          '${_menus.length} menu tersedia',
          style: const TextStyle(color: Colors.black54, fontSize: 13),
        ),
        const SizedBox(height: 18),
        TextField(
          controller: _searchController,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'Cari nama menu...',
            prefixIcon: const Icon(Icons.search),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(vertical: 13),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 15),
        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _categories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final category = _categories[index];
              final selected = _selectedCategory == category;

              return ChoiceChip(
                label: Text(category),
                selected: selected,
                selectedColor: primaryRed,
                backgroundColor: Colors.white,
                labelStyle: TextStyle(
                  color: selected ? Colors.white : Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
                onSelected: (_) {
                  setState(() {
                    _selectedCategory = category;
                  });
                },
              );
            },
          ),
        ),
      ],
    );
  }

  // Kartu satu menu.

  // Membuat kartu produk yang ditampilkan pada daftar menu.
  Widget _buildMenuCard(MenuModel menu) {
    // Mengambil jumlah produk yang sudah dimasukkan ke keranjang.
    final quantity = _cart[menu.id] ?? 0;

    return Container(
      // Mengatur tampilan luar kartu.
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),

      // Memastikan gambar dan isi kartu mengikuti sudut membulat.
      clipBehavior: Clip.antiAlias,

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Menampilkan foto produk dengan tinggi yang konsisten.
          SizedBox(
            height: 145,
            width: double.infinity,
            child: Image.asset(
              'assets/images/ayam_panggang.png',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return _buildImagePlaceholder();
              },
            ),
          ),

          // Menampilkan informasi produk dan tombol tambah.
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(11, 10, 11, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Menampilkan kategori produk.
                  Text(
                    menu.category,
                    style: const TextStyle(
                      color: primaryRed,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 5),

                  // Menampilkan nama produk.
                  Text(
                    menu.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 7),

                  // Menampilkan harga produk dalam format Rupiah.
                  Text(
                    _formatRupiah(menu.price),
                    style: const TextStyle(
                      color: primaryRed,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),

                  const Spacer(),

                  // Tombol untuk menambahkan produk ke keranjang.
                  SizedBox(
                    width: double.infinity,
                    height: 36,
                    child: OutlinedButton.icon(
                      onPressed: () => _addToCart(menu),
                      icon: const Icon(Icons.add, size: 17),
                      label: Text(
                        quantity > 0 ? 'Tambah ($quantity)' : 'Tambah',
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: primaryRed,
                        side: const BorderSide(color: primaryRed),
                        backgroundColor: const Color(0xFFFFF7F7),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(7),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImagePlaceholder() {
    return Container(
      width: double.infinity,
      color: const Color(0xFFEEEEEE),
      child: const Center(
        child: Icon(Icons.fastfood, size: 48, color: Colors.black26),
      ),
    );
  }

  // Menampilkan daftar menu.
  Widget _buildMenuList() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: primaryRed));
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: primaryRed, size: 45),
            const SizedBox(height: 10),
            Text(_errorMessage!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _loadMenus,
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }

    final menus = _filteredMenus;

    if (menus.isEmpty) {
      return const Center(child: Text('Menu tidak ditemukan.'));
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 850
            ? 4
            : constraints.maxWidth >= 550
            ? 3
            : 2;

        return GridView.builder(
          padding: const EdgeInsets.only(top: 18, bottom: 20),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            // Mengatur perbandingan lebar dan tinggi kartu produk.
            childAspectRatio: 0.72,
          ),
          itemCount: menus.length,
          itemBuilder: (context, index) {
            return _buildMenuCard(menus[index]);
          },
        );
      },
    );
  }

  // Panel keranjang pesanan.

  // Membuat panel keranjang untuk menampilkan pesanan pelanggan.
  Widget _buildCart() {
    // Mengubah data keranjang menjadi daftar agar mudah ditampilkan.
    final cartEntries = _cart.entries.toList();

    return Container(
      // Memberikan ruang di dalam panel keranjang.
      padding: const EdgeInsets.all(20),

      // Mengatur tampilan panel keranjang.
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Bagian judul keranjang dan jumlah pesanan.
          Row(
            children: [
              const Icon(
                Icons.shopping_cart_outlined,
                color: primaryRed,
                size: 23,
              ),
              const SizedBox(width: 10),

              // Judul panel keranjang.
              const Expanded(
                child: Text(
                  'Keranjang Pesanan',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),

              // Badge merah yang menunjukkan jumlah seluruh item.
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEEEE),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$_totalItems Item',
                  style: const TextStyle(
                    color: primaryRed,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),

          // Garis pemisah antara judul dan isi keranjang.
          const Divider(height: 28),

          // Area utama yang menampilkan isi keranjang.
          Expanded(
            child: cartEntries.isEmpty
                // Tampilan ketika belum ada menu yang dipilih.
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 65,
                          height: 65,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF1F1),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(
                            Icons.shopping_cart_outlined,
                            size: 32,
                            color: primaryRed,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Keranjang masih kosong',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Pilih menu dari daftar untuk memulai transaksi.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.black54, fontSize: 12),
                        ),
                      ],
                    ),
                  )
                // Menampilkan daftar menu yang sudah dipilih.
                : ListView.separated(
                    itemCount: cartEntries.length,

                    // Memberikan garis pemisah antarproduk.
                    separatorBuilder: (_, _) => const Divider(height: 24),

                    itemBuilder: (context, index) {
                      // Mengambil data produk dari keranjang.
                      final entry = cartEntries[index];

                      // Mencari informasi menu berdasarkan ID.
                      final menu = _menus.firstWhere(
                        (item) => item.id == entry.key,
                      );

                      // Mengambil jumlah produk yang dipesan.
                      final quantity = entry.value;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Nama produk dan tombol hapus.
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  menu.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                              ),

                              // Menghapus produk dari keranjang.
                              IconButton(
                                onPressed: () => _removeFromCart(menu),
                                tooltip: 'Hapus produk',
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.red,
                                  size: 20,
                                ),
                              ),
                            ],
                          ),

                          // Menampilkan subtotal produk.
                          Text(
                            _formatRupiah(menu.price * quantity),
                            style: const TextStyle(
                              color: primaryRed,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),

                          const SizedBox(height: 9),

                          // Tombol untuk mengatur jumlah produk.
                          Row(
                            children: [
                              _quantityButton(
                                Icons.remove,
                                () => _decreaseQuantity(menu),
                              ),

                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                ),
                                child: Text(
                                  '$quantity',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),

                              _quantityButton(
                                Icons.add,
                                () => _addToCart(menu),
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
          ),

          // Memisahkan daftar pesanan dan ringkasan pembayaran.
          const Divider(height: 28),

          // Menampilkan jumlah seluruh item.
          _buildSummaryRow('Jumlah item', '$_totalItems'),

          const SizedBox(height: 12),

          // Menampilkan total harga seluruh pesanan.
          _buildSummaryRow(
            'Total pembayaran',
            _formatRupiah(_totalPrice),
            isTotal: true,
          ),

          const SizedBox(height: 18),

          // Tombol untuk melanjutkan ke pembayaran.
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton(
              // Tombol tidak aktif jika keranjang masih kosong.
              // Membuka halaman konfirmasi dengan membawa data keranjang.
              onPressed: _cart.isEmpty
                  ? null
                  : () async {
                      // Membuka halaman konfirmasi dan membawa data keranjang.
                      final hasil = await Navigator.push<bool>(
                        context,
                        MaterialPageRoute(
                          builder: (context) => KonfirmasiPembayaranScreen(
                            cart: {
                              for (final menu in _menus)
                                if (_cart.containsKey(menu.id))
                                  menu: _cart[menu.id]!,
                            },
                          ),
                        ),
                      );

                      // Mengosongkan keranjang jika transaksi berhasil dibuat.
                      if (hasil == true && mounted) {
                        setState(() {
                          _cart.clear();
                        });
                      }
                    },
              // Mengatur warna dan bentuk tombol.
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryRed,
                foregroundColor: Colors.white,
                disabledBackgroundColor: Colors.grey.shade300,
                disabledForegroundColor: Colors.grey.shade600,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),

              child: const Text(
                'Lanjut Pembayaran',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _quantityButton(IconData icon, VoidCallback onPressed) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        width: 29,
        height: 29,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Icon(icon, size: 17),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: isTotal ? 18 : 14,
            color: isTotal ? primaryRed : Colors.black87,
          ),
        ),
      ],
    );
  }

  @override
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Menggunakan latar belakang abu-abu muda.
      backgroundColor: backgroundColor,

      body: SafeArea(
        child: Column(
          children: [
            // Menampilkan header aplikasi.
            _buildHeader(),

            // Menggunakan sisa tinggi layar untuk konten utama.
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // Membatasi lebar konten agar tetap proporsional.
                  return Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1120),

                      // Memberikan jarak antara konten dan tepi layar.
                      child: Padding(
                        padding: const EdgeInsets.all(20),

                        // Menyesuaikan susunan berdasarkan lebar layar.
                        child: constraints.maxWidth >= 950
                            ? Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  // Panel daftar menu di sebelah kiri.
                                  Expanded(
                                    flex: 7,
                                    child: Container(
                                      padding: const EdgeInsets.all(22),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: Colors.grey.shade200,
                                        ),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          // Judul, pencarian, dan kategori.
                                          _buildMenuHeader(),

                                          const SizedBox(height: 8),

                                          // Daftar kartu menu dari Laravel.
                                          Expanded(child: _buildMenuList()),
                                        ],
                                      ),
                                    ),
                                  ),

                                  const SizedBox(width: 18),

                                  // Panel keranjang di sebelah kanan.
                                  Expanded(flex: 4, child: _buildCart()),
                                ],
                              )
                            // Susunan vertikal untuk layar yang lebih kecil.
                            : Column(
                                children: [
                                  // Panel daftar menu.
                                  Expanded(
                                    flex: 6,
                                    child: Container(
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: Colors.grey.shade200,
                                        ),
                                      ),
                                      child: Column(
                                        children: [
                                          // Bagian pencarian dan filter.
                                          _buildMenuHeader(),

                                          const SizedBox(height: 8),

                                          // Daftar menu.
                                          Expanded(child: _buildMenuList()),
                                        ],
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 14),

                                  // Keranjang pada bagian bawah.
                                  Expanded(flex: 4, child: _buildCart()),
                                ],
                              ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
