import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../config/app_routes.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/location_service.dart';

// Halaman untuk menentukan lokasi setelah login berhasil.
class LocationScreen extends StatefulWidget {
  // Menyimpan data pengguna yang berhasil login.
  final UserModel user;

  const LocationScreen({super.key, required this.user});

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  // Controller untuk membaca dan mengubah input latitude.
  final TextEditingController _latitudeController = TextEditingController();

  // Controller untuk membaca dan mengubah input longitude.
  final TextEditingController _longitudeController = TextEditingController();

  // Controller untuk mengatur posisi dan zoom peta.
  final MapController _mapController = MapController();

  // Service untuk mengambil lokasi GPS perangkat.
  final LocationService _locationService = LocationService();

  // Service untuk menyimpan lokasi dan mengelola autentikasi.
  final AuthService _authService = AuthService();

  // Mengatur status proses pengambilan GPS.
  bool _isLoadingLocation = false;

  // Mengatur status proses menyimpan lokasi.
  bool _isSavingLocation = false;

  // Menandai apakah peta sudah siap digunakan.
  bool _mapReady = false;

  // Menampilkan informasi status lokasi kepada pengguna.
  String _locationMessage =
      'Ambil lokasi GPS atau isi koordinat secara manual.';

  // Warna utama aplikasi.
  static const Color _primaryRed = Color(0xFFCE0000);

  // Titik awal peta menggunakan pusat Kota Surakarta.
  // Titik ini hanya sebagai tampilan awal, bukan lokasi GPS pengguna.
  static const LatLng _defaultMapCenter = LatLng(-7.5666, 110.8167);

  @override
  void dispose() {
    // Membersihkan controller ketika halaman ditutup.
    _latitudeController.dispose();
    _longitudeController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  // Mengambil nilai koordinat dari input pengguna.
  LatLng? _readCoordinates() {
    final latitude = double.tryParse(_latitudeController.text.trim());
    final longitude = double.tryParse(_longitudeController.text.trim());

    // Tidak membuat marker jika input belum lengkap atau bukan angka.
    if (latitude == null || longitude == null) return null;

    // Memastikan latitude berada pada rentang -90 sampai 90.
    if (latitude < -90 || latitude > 90) return null;

    // Memastikan longitude berada pada rentang -180 sampai 180.
    if (longitude < -180 || longitude > 180) return null;

    return LatLng(latitude, longitude);
  }

  // Memindahkan peta mengikuti koordinat yang sedang digunakan.
  void _moveMapToCoordinates() {
    final point = _readCoordinates();

    // Peta hanya dipindahkan jika sudah siap dan koordinat valid.
    if (!_mapReady || point == null) return;

    _mapController.move(point, 16);
  }

  // Mengambil lokasi GPS perangkat secara otomatis.
  Future<void> _getCurrentLocation() async {
    // Mencegah proses GPS berjalan berulang secara bersamaan.
    if (_isLoadingLocation) return;

    setState(() {
      _isLoadingLocation = true;
      _locationMessage = 'Sedang mengambil lokasi perangkat...';
    });

    try {
      // Meminta koordinat GPS melalui LocationService.
      // Service akan mengelola permintaan izin lokasi perangkat.
      final position = await _locationService.getCurrentLocation();

      if (!mounted) return;

      // Memasukkan hasil GPS ke kolom latitude dan longitude.
      setState(() {
        _latitudeController.text = position.latitude.toStringAsFixed(6);
        _longitudeController.text = position.longitude.toStringAsFixed(6);
        _locationMessage = 'Lokasi GPS berhasil ditemukan.';
      });

      // Memindahkan peta setelah tampilan selesai diperbarui.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _moveMapToCoordinates();
        }
      });
    } catch (error) {
      if (!mounted) return;

      // Menampilkan pesan jika GPS gagal diperoleh.
      setState(() {
        _locationMessage = error.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      // Menghentikan indikator loading setelah proses selesai.
      if (mounted) {
        setState(() {
          _isLoadingLocation = false;
        });
      }
    }
  }

  // Memeriksa input dan menyimpan koordinat yang dipilih.
  Future<void> _continueToDashboard() async {
    // Membaca koordinat dari kedua kolom input.
    final latitude = double.tryParse(_latitudeController.text.trim());
    final longitude = double.tryParse(_longitudeController.text.trim());

    // Memastikan kedua koordinat sudah diisi.
    if (latitude == null || longitude == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Latitude dan longitude wajib diisi dengan angka.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Memvalidasi batas nilai latitude.
    if (latitude < -90 || latitude > 90) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Latitude harus berada di antara -90 sampai 90.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Memvalidasi batas nilai longitude.
    if (longitude < -180 || longitude > 180) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Longitude harus berada di antara -180 sampai 180.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isSavingLocation = true;
    });

    try {
      // Menyimpan koordinat pilihan pengguna ke penyimpanan lokal.
      await _authService.saveLocation(latitude: latitude, longitude: longitude);

      if (!mounted) return;

      // Menentukan halaman tujuan berdasarkan role pengguna.
      final destination = widget.user.isAdmin
          ? AppRoutes.admin
          : AppRoutes.kasir;

      // Melanjutkan ke halaman sesuai role setelah lokasi tersimpan.
      Navigator.pushReplacementNamed(
        context,
        destination,
        arguments: widget.user,
      );
    } catch (error) {
      if (!mounted) return;

      // Menampilkan pesan jika lokasi gagal disimpan.
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan lokasi: $error'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      // Menghentikan indikator loading jika halaman masih aktif.
      if (mounted) {
        setState(() {
          _isSavingLocation = false;
        });
      }
    }
  }

  // Membuat kolom input koordinat yang dapat diedit manual.
  Widget _buildCoordinateField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required IconData icon,
  }) {
    return TextFormField(
      // Controller menyimpan nilai koordinat yang diketik pengguna.
      controller: controller,

      // Menggunakan keyboard angka dengan tanda negatif dan desimal.
      keyboardType: const TextInputType.numberWithOptions(
        decimal: true,
        signed: true,
      ),

      // Mengizinkan angka, tanda minus, dan titik desimal.
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^-?[0-9]*\.?[0-9]*')),
      ],

      // Memperbarui marker peta saat nilai koordinat berubah.
      onChanged: (_) {
        setState(() {
          _locationMessage = 'Koordinat sedang diedit.';
        });

        _moveMapToCoordinates();
      },

      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: _primaryRed),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: _primaryRed, width: 1.5),
        ),
      ),
    );
  }

  // Membuat peta interaktif dengan marker sesuai koordinat input.
  Widget _buildLocationMap() {
    // Mengambil koordinat valid dari input pengguna.
    final currentPoint = _readCoordinates();

    // Jika input belum valid, gunakan titik awal peta.
    final mapCenter = currentPoint ?? _defaultMapCenter;

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: double.infinity,
        height: 250,
        child: FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            // Menentukan titik tengah awal peta.
            initialCenter: mapCenter,

            // Mengatur zoom awal berdasarkan ketersediaan koordinat.
            initialZoom: currentPoint == null ? 12 : 16,

            minZoom: 2,
            maxZoom: 18,

            // Menandai bahwa peta sudah siap menerima perintah.
            onMapReady: () {
              _mapReady = true;
              _moveMapToCoordinates();
            },
          ),
          children: [
            // Memuat gambar tile peta dari OpenStreetMap.
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.ayamjagal.appmobile',
            ),

            // Menampilkan marker jika koordinat yang dimasukkan valid.
            if (currentPoint != null)
              MarkerLayer(
                markers: [
                  Marker(
                    point: currentPoint,
                    width: 55,
                    height: 55,
                    child: const Icon(
                      Icons.location_on,
                      color: Colors.red,
                      size: 48,
                    ),
                  ),
                ],
              ),

            // Menampilkan atribusi sumber peta OpenStreetMap.
            Padding(
              padding: const EdgeInsets.all(4),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Text(
                    '© OpenStreetMap contributors',
                    style: TextStyle(fontSize: 10, color: Colors.black),
                  ),
                ),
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
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        // Menampilkan judul halaman lokasi.
        title: const Text('Pengaturan Lokasi'),
        backgroundColor: _primaryRed,
        foregroundColor: Colors.white,

        // Mencegah pengguna kembali ke halaman login secara tidak sengaja.
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Menampilkan informasi pengguna yang sudah login.
              const Icon(Icons.location_on, color: _primaryRed, size: 48),
              const SizedBox(height: 8),

              const Text(
                'Tentukan Lokasi Anda',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 6),

              // Menampilkan nama pengguna dari hasil autentikasi.
              Text(
                'Login berhasil. Selamat datang, ${widget.user.namaLengkap}.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black54, fontSize: 13),
              ),

              const SizedBox(height: 24),

              // Menampilkan tombol untuk memperoleh GPS secara otomatis.
              OutlinedButton.icon(
                onPressed: _isLoadingLocation ? null : _getCurrentLocation,
                icon: _isLoadingLocation
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.my_location),
                label: Text(
                  _isLoadingLocation
                      ? 'Mengambil lokasi GPS...'
                      : 'Gunakan Lokasi GPS',
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _primaryRed,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),

              const SizedBox(height: 18),

              // Menampilkan status pengambilan atau pengeditan lokasi.
              Text(
                _locationMessage,
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),

              const SizedBox(height: 16),

              // Input latitude dapat diisi GPS atau diketik manual.
              _buildCoordinateField(
                label: 'Latitude',
                hint: 'Contoh: -7.566600',
                controller: _latitudeController,
                icon: Icons.north,
              ),

              const SizedBox(height: 14),

              // Input longitude dapat diisi GPS atau diketik manual.
              _buildCoordinateField(
                label: 'Longitude',
                hint: 'Contoh: 110.816700',
                controller: _longitudeController,
                icon: Icons.east,
              ),

              const SizedBox(height: 20),

              // Judul bagian peta.
              const Text(
                'Peta Lokasi',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 10),

              // Menampilkan peta dan marker berdasarkan koordinat input.
              _buildLocationMap(),

              const SizedBox(height: 8),

              const Text(
                'Marker akan mengikuti koordinat yang Anda masukkan.',
                style: TextStyle(fontSize: 11, color: Colors.black54),
              ),

              const SizedBox(height: 24),

              // Tombol menyimpan lokasi dan melanjutkan ke halaman role.
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _isSavingLocation ? null : _continueToDashboard,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryRed,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: _isSavingLocation
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          'Simpan Lokasi dan Lanjutkan',
                          style: TextStyle(fontWeight: FontWeight.bold),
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
