import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'pilih_peran_screen.dart'; // Pastikan file ini sudah ada

class BuatAlamatScreen extends StatefulWidget {
  const BuatAlamatScreen({super.key});

  @override
  State<BuatAlamatScreen> createState() => _BuatAlamatScreenState();
}

class _BuatAlamatScreenState extends State<BuatAlamatScreen> {
  final TextEditingController _alamatController = TextEditingController();
  final MapController _mapController = MapController();

  // Default: tengah Indonesia, dipakai kalau GPS gagal/ditolak (fallback peta kosong)
  LatLng _pinLocation = const LatLng(-2.5489, 118.0149);
  bool _gpsBerhasil = false;
  bool _isLoadingLokasi = true;
  bool _isSaving = false;
  bool _dilewatiManual = false;

  @override
  void initState() {
    super.initState();
    _ambilLokasiAwal();
  }

  @override
  void dispose() {
    _alamatController.dispose();
    super.dispose();
  }

  Future<void> _ambilLokasiAwal() async {
    try {
      final layananAktif = await Geolocator.isLocationServiceEnabled();
      if (!layananAktif) {
        setState(() {
          _gpsBerhasil = false;
          _isLoadingLokasi = false;
        });
        return;
      }

      LocationPermission izin = await Geolocator.checkPermission();
      if (izin == LocationPermission.denied) {
        izin = await Geolocator.requestPermission();
      }

      if (izin == LocationPermission.denied ||
          izin == LocationPermission.deniedForever) {
        setState(() {
          _gpsBerhasil = false;
          _isLoadingLokasi = false;
        });
        return;
      }

      // PERBAIKAN: Tambahkan timeLimit agar tidak hang di emulator
      final posisi = await Geolocator.getCurrentPosition(
        timeLimit: const Duration(seconds: 5),
      );

      if (_dilewatiManual) return;

      setState(() {
        _pinLocation = LatLng(posisi.latitude, posisi.longitude);
        _gpsBerhasil = true;
        _isLoadingLokasi = false;
      });
      _mapController.move(_pinLocation, 16);
    } catch (e) {
      // Jika GPS gagal dalam 5 detik (timeout), akan masuk ke sini
      // dan peta tetap muncul tanpa loading
      if (_dilewatiManual) return;
      setState(() {
        _gpsBerhasil = false;
        _isLoadingLokasi = false;
      });
    }
  }

  Future<void> _simpanAlamat() async {
    if (_alamatController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama alamat wajib diisi (misal: Rumah)')),
      );
      return;
    }

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sesi login tidak ditemukan')),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('alamat')
          .add({
            'nama_alamat': _alamatController.text.trim(),
            'latitude': _pinLocation.latitude,
            'longitude': _pinLocation.longitude,
            'is_alamat_utama': true,
          });

      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const PilihPeranScreen()),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal simpan alamat: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0FDF4),
      appBar: AppBar(
        title: const Text(
          'Buat Alamat Pertama',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1A2E1D),
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: Color(0xFF1A2E1D)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFFE5E7EB), height: 1),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 16, bottom: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildStep(1, 'Profil', true),
                  _buildLine(true),
                  _buildStep(2, 'Alamat', true),
                  _buildLine(false),
                  _buildStep(3, 'Peran', false),
                ],
              ),
            ),

            Container(
              margin: const EdgeInsets.all(16),
              height: 220,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: _isLoadingLokasi
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const CircularProgressIndicator(
                            color: Color(0xFF16A34A),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Mendeteksi lokasi GPS...',
                            style: TextStyle(
                              fontSize: 13,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: () {
                              setState(() {
                                _dilewatiManual = true;
                                _gpsBerhasil = false;
                                _isLoadingLokasi = false;
                              });
                            },
                            child: const Text(
                              'Lewati & Pilih Manual',
                              style: TextStyle(
                                color: Color(0xFF16A34A),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : Stack(
                      alignment: Alignment.center,
                      children: [
                        FlutterMap(
                          mapController: _mapController,
                          options: MapOptions(
                            initialCenter: _pinLocation,
                            initialZoom: _gpsBerhasil ? 16 : 4,
                            onPositionChanged: (camera, hasGesture) {
                              if (hasGesture) {
                                setState(() => _pinLocation = camera.center);
                              }
                            },
                          ),
                          children: [
                            TileLayer(
                              urlTemplate:
                                  'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                              userAgentPackageName: 'com.dinoco.app',
                            ),
                          ],
                        ),
                        Transform.translate(
                          offset: const Offset(
                            0,
                            -20,
                          ), // geser ke atas setengah tinggi ikon
                          child: const Icon(
                            Icons.location_on,
                            color: Color(0xFF16A34A),
                            size: 40,
                          ),
                        ),
                        Positioned(
                          bottom: 10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.95),
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.1),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                            child: const Row(
                              children: [
                                Icon(
                                  Icons.push_pin,
                                  size: 14,
                                  color: Color(0xFFD97706),
                                ),
                                SizedBox(width: 6),
                                Text(
                                  'Geser peta untuk menyesuaikan pin',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF1A2E1D),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
            ),

            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: _gpsBerhasil
                    ? const Color(0xFFDCFCE7)
                    : const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(
                    _gpsBerhasil ? Icons.gps_fixed : Icons.gps_off,
                    size: 16,
                    color: _gpsBerhasil
                        ? const Color(0xFF15803D)
                        : const Color(0xFFD97706),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _gpsBerhasil
                          ? 'GPS aktif · Koordinat terdeteksi otomatis'
                          : 'GPS tidak aktif · Geser peta manual untuk pilih lokasi',
                      style: TextStyle(
                        fontSize: 12,
                        color: _gpsBerhasil
                            ? const Color(0xFF15803D)
                            : const Color(0xFFD97706),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Nama Alamat (Privat)',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A2E1D),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextFormField(
                controller: _alamatController,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: const Color(0xFFF9FAFB),
                  hintText: 'Rumah / Kantor / dll',
                  hintStyle: const TextStyle(
                    color: Color(0xFF9CA3AF),
                    fontSize: 14,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: Color(0xFF16A34A),
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(left: 16, right: 16, top: 8),
              child: Text(
                '🔒 Nama ini hanya terlihat oleh kamu, tidak ditampilkan ke pengguna lain',
                style: TextStyle(fontSize: 11, color: Color(0xFF6B7280)),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFE5E7EB))),
        ),
        child: ElevatedButton(
          onPressed: _isSaving ? null : _simpanAlamat,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF16A34A),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            elevation: 0,
          ),
          child: _isSaving
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text(
                  'Simpan Lokasi',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
        ),
      ),
    );
  }

  Widget _buildStep(int step, String label, bool isActive) {
    return Column(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: isActive ? const Color(0xFF16A34A) : const Color(0xFFE5E7EB),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              step.toString(),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: isActive ? Colors.white : const Color(0xFF6B7280),
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: isActive ? const Color(0xFF16A34A) : const Color(0xFF6B7280),
          ),
        ),
      ],
    );
  }

  Widget _buildLine(bool isActive) {
    return Container(
      width: 40,
      height: 2,
      margin: const EdgeInsets.only(bottom: 16, left: 8, right: 8),
      color: isActive ? const Color(0xFF16A34A) : const Color(0xFFE5E7EB),
    );
  }
}
