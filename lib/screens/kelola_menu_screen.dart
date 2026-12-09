import 'package:flutter/material.dart';

import '../models/admin_menu_model.dart';
import '../models/user_model.dart';
import '../services/menu_management_service.dart';

class KelolaMenuScreen extends StatefulWidget {
  // Data pengguna yang sedang login sebagai Admin.
  final UserModel user;

  const KelolaMenuScreen({super.key, required this.user});

  @override
  State<KelolaMenuScreen> createState() => _KelolaMenuScreenState();
}

class _KelolaMenuScreenState extends State<KelolaMenuScreen> {
  // Warna utama mengikuti Dashboard Admin Ayam Jagal.
  static const red = Color(0xFFCC0000);

  // Service untuk komunikasi CRUD dengan Laravel.
  final MenuManagementService service = MenuManagementService();

  // Menyimpan daftar menu yang diterima dari database.
  List<AdminMenuModel> menus = [];

  // Mengontrol indikator loading dan pencarian.
  bool loading = true;
  String keyword = '';

  @override
  void initState() {
    super.initState();

    // Memuat data menu ketika halaman pertama kali dibuka.
    loadMenus();
  }

  // ==========================================================
  // BAGIAN 1: MEMUAT DATA MENU
  // ==========================================================

  Future<void> loadMenus() async {
    setState(() => loading = true);

    try {
      // Mengambil seluruh menu melalui API Admin.
      menus = await service.fetchMenus();
    } catch (e) {
      // Menampilkan pesan jika server atau API bermasalah.
      if (mounted) showMessage('Gagal memuat menu: $e');
    }

    // Memastikan widget masih aktif sebelum memperbarui tampilan.
    if (mounted) setState(() => loading = false);
  }

  // Menampilkan notifikasi operasi kepada pengguna.
  void showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // ==========================================================
  // BAGIAN 2: FORM TAMBAH DAN EDIT MENU
  // ==========================================================

  Future<void> showMenuForm([AdminMenuModel? menu]) async {
    // Jika menu dikirim, form digunakan untuk edit.
    // Jika null, form digunakan untuk menambah menu baru.
    final name = TextEditingController(text: menu?.name ?? '');
    final description = TextEditingController(text: menu?.description ?? '');
    final price = TextEditingController(
      text: menu == null ? '' : menu.price.toStringAsFixed(0),
    );

    // Pilihan kategori harus sesuai validasi Laravel.
    const categories = ['Makanan', 'Minuman', 'Paket', 'Tambahan'];

    String category = categories.contains(menu?.category)
        ? menu!.category
        : categories.first;

    final formKey = GlobalKey<FormState>();

    // Dialog akan mengembalikan true jika penyimpanan berhasil.
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(menu == null ? 'Tambah Menu' : 'Edit Menu'),

          // Form dapat digulir agar nyaman digunakan di layar kecil.
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Input nama menu.
                  TextFormField(
                    controller: name,
                    decoration: const InputDecoration(labelText: 'Nama Menu'),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Nama menu wajib diisi'
                        : null,
                  ),

                  // Input deskripsi menu.
                  TextFormField(
                    controller: description,
                    decoration: const InputDecoration(labelText: 'Deskripsi'),
                  ),

                  // Dropdown kategori menu.
                  DropdownButtonFormField<String>(
                    initialValue: category,
                    decoration: const InputDecoration(labelText: 'Kategori'),
                    items: categories
                        .map(
                          (item) =>
                              DropdownMenuItem(value: item, child: Text(item)),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => category = value);
                      }
                    },
                  ),

                  // Input harga hanya menerima angka.
                  TextFormField(
                    controller: price,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Harga',
                      prefixText: 'Rp ',
                    ),
                    validator: (value) {
                      final number = double.tryParse(value ?? '');

                      if (number == null || number < 1) {
                        return 'Harga tidak valid';
                      }

                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),

          // Tombol aksi pada form.
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: red,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                // Form tidak diproses jika validasi gagal.
                if (!formKey.currentState!.validate()) return;

                try {
                  if (menu == null) {
                    // Mengirim data menu baru ke Laravel.
                    await service.createMenu(
                      name: name.text.trim(),
                      description: description.text.trim(),
                      category: category,
                      price: double.parse(price.text),
                    );
                  } else {
                    // Memperbarui menu berdasarkan ID.
                    await service.updateMenu(
                      id: menu.id,
                      name: name.text.trim(),
                      description: description.text.trim(),
                      category: category,
                      price: double.parse(price.text),
                    );
                  }

                  if (dialogContext.mounted) {
                    Navigator.pop(dialogContext, true);
                  }
                } catch (e) {
                  // Menampilkan error tanpa menutup form.
                  if (dialogContext.mounted) {
                    ScaffoldMessenger.of(dialogContext).showSnackBar(
                      SnackBar(content: Text('Gagal menyimpan: $e')),
                    );
                  }
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );

    // Membersihkan controller setelah dialog ditutup.
    name.dispose();
    description.dispose();
    price.dispose();

    // Memuat ulang daftar menu setelah penyimpanan berhasil.
    if (result == true && mounted) {
      showMessage('Menu berhasil disimpan.');
      await loadMenus();
    }
  }

  // ==========================================================
  // BAGIAN 3: HAPUS MENU
  // ==========================================================

  Future<void> deleteMenu(AdminMenuModel menu) async {
    // Meminta konfirmasi agar menu tidak terhapus tanpa sengaja.
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Menu'),
        content: Text('Apakah Anda yakin menghapus "${menu.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus', style: TextStyle(color: red)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      // Menghapus menu berdasarkan ID melalui API Laravel.
      await service.deleteMenu(menu.id);

      showMessage('Menu berhasil dihapus.');
      await loadMenus();
    } catch (e) {
      showMessage('Gagal menghapus menu: $e');
    }
  }

  // ==========================================================
  // BAGIAN 4: MENGUBAH STATUS MENU
  // ==========================================================

  Future<void> toggleMenu(AdminMenuModel menu) async {
    try {
      // Mengubah status tersedia menjadi tidak tersedia,
      // atau sebaliknya melalui endpoint PATCH.
      await service.toggleStatus(menu.id);

      showMessage('Status menu berhasil diperbarui.');
      await loadMenus();
    } catch (e) {
      showMessage('Gagal mengubah status: $e');
    }
  }

  // Mengubah angka menjadi format mata uang Rupiah.
  String rupiah(double value) {
    final number = value.toInt().toString();

    return 'Rp ${number.replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (match) => '${match[1]}.')}';
  }

  // ==========================================================
  // BAGIAN 5: TAMPILAN HALAMAN KELOLA MENU
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    // Menyaring menu berdasarkan kata kunci pencarian.
    final filtered = menus.where((menu) {
      return menu.name.toLowerCase().contains(keyword.toLowerCase());
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Judul halaman dan tombol tambah.
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kelola Menu & Harga',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Atur daftar menu dan harga produk.',
                      style: TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => showMenuForm(),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Tambah'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: red,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),

        // Kolom pencarian menu berdasarkan nama.
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            onChanged: (value) => setState(() => keyword = value),
            decoration: InputDecoration(
              hintText: 'Cari nama menu...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),

        // Area daftar menu.
        Expanded(
          child: loading
              ? const Center(child: CircularProgressIndicator(color: red))
              : RefreshIndicator(
                  // Tarik layar ke bawah untuk memuat ulang data.
                  onRefresh: loadMenus,
                  child: filtered.isEmpty
                      ? ListView(
                          children: const [
                            SizedBox(height: 100),
                            Icon(
                              Icons.restaurant_menu,
                              size: 55,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 12),
                            Center(child: Text('Belum ada menu tersedia.')),
                          ],
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final menu = filtered[index];

                            // Setiap menu ditampilkan sebagai kartu.
                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: ListTile(
                                contentPadding: const EdgeInsets.all(12),

                                // Ikon kategori menu.
                                leading: const CircleAvatar(
                                  backgroundColor: Color(0xFFFEE4E2),
                                  child: Icon(Icons.restaurant, color: red),
                                ),

                                // Informasi utama menu.
                                title: Text(
                                  menu.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(menu.category),
                                    Text(
                                      rupiah(menu.price),
                                      style: const TextStyle(
                                        color: red,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      menu.status
                                          ? 'Tersedia'
                                          : 'Tidak tersedia',
                                      style: TextStyle(
                                        color: menu.status
                                            ? Colors.green
                                            : Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),

                                // Menu aksi untuk edit, status, dan hapus.
                                trailing: PopupMenuButton<String>(
                                  onSelected: (value) {
                                    if (value == 'edit') {
                                      showMenuForm(menu);
                                    } else if (value == 'status') {
                                      toggleMenu(menu);
                                    } else if (value == 'delete') {
                                      deleteMenu(menu);
                                    }
                                  },
                                  itemBuilder: (context) => [
                                    const PopupMenuItem(
                                      value: 'edit',
                                      child: Text('Edit'),
                                    ),
                                    PopupMenuItem(
                                      value: 'status',
                                      child: Text(
                                        menu.status
                                            ? 'Nonaktifkan'
                                            : 'Aktifkan',
                                      ),
                                    ),
                                    const PopupMenuItem(
                                      value: 'delete',
                                      child: Text('Hapus'),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
        ),
      ],
    );
  }
}
