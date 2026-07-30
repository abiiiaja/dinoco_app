import 'package:flutter/material.dart';
import 'pilih_peran_screen.dart';

class BuatAlamatScreen extends StatefulWidget {
  const BuatAlamatScreen({super.key});

  @override
  State<BuatAlamatScreen> createState() => _BuatAlamatScreenState();
}

class _BuatAlamatScreenState extends State<BuatAlamatScreen> {
  final TextEditingController _namaAlamatController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _namaAlamatController.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    setState(() {});
  }

  @override
  void dispose() {
    _namaAlamatController.removeListener(_onTextChanged);
    _namaAlamatController.dispose();
    super.dispose();
  }

  bool get _isFormValid => _namaAlamatController.text.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0FDF4),
      appBar: AppBar(
        title: const Text('Buat Alamat Pertama', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1A2E1D))),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: Color(0xFF1A2E1D)),
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1.0), child: Container(color: const Color(0xFFE5E7EB), height: 1.0)),
      ),
      // Menggunakan SingleChildScrollView murni agar tidak ada masalah layout framework / frame drop saat keyboard muncul
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Stepper Header ---
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE5E7EB))),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildStepCircle('1', true),
                  _buildStepLine(true),
                  _buildStepCircle('2', true),
                  _buildStepLine(false),
                  _buildStepCircle('3', false),
                ],
              ),
            ),
            const SizedBox(height: 16),
            
            // --- Mock Maps Ala-ala (Ringan dan tidak nge-frame) ---
            Container(
              height: 180,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFCBD5E1)),
              ),
              child: Stack(
                children: [
                  // Desain peta sederhana yang ringan
                  Center(
                    child: Container(
                      width: double.infinity,
                      height: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        color: const Color(0xFFE2E8F0),
                      ),
                      child: const Center(
                        child: Text(
                          '🗺️ [ Peta Lokasi ]',
                          style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                      ),
                    ),
                  ),
                  // Marker Pin Lokasi di tengah
                  const Center(
                    child: Icon(Icons.location_pin, color: Color(0xFFDC2626), size: 40),
                  ),
                  // Label GPS Info di bawah peta
                  Positioned(
                    bottom: 12, left: 12, right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4)],
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.gps_fixed, color: Color(0xFF16A34A), size: 16),
                          SizedBox(width: 8),
                          Text('GPS aktif - Koordinat terdeteksi otomatis', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF1A2E1D))),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // --- Input Nama Alamat ---
            const Text('Nama Alamat (Privat)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF1A2E1D))),
            const SizedBox(height: 8),
            TextFormField(
              controller: _namaAlamatController,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                hintText: 'Rumah / Kantor / dll',
                hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 13),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF16A34A))),
              ),
            ),
            const SizedBox(height: 8),
            const Text('🔒 Nama ini hanya terlihat oleh kamu, tidak ditampilkan ke pengguna lain', style: TextStyle(fontSize: 11, color: Color(0xFF6B7280))),
            const SizedBox(height: 30),

            // --- Tombol Simpan Lokasi ---
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                // Jika belum diisi, tombol non-aktif (null) sehingga otomatis jadi abu-abu
                onPressed: _isFormValid
                    ? () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const PilihPeranScreen()));
                      }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF16A34A),
                  disabledBackgroundColor: const Color(0xFFE5E7EB), // Warna abu-abu saat belum diisi
                  foregroundColor: Colors.white,
                  disabledForegroundColor: const Color(0xFF9CA3AF), // Warna teks saat abu-abu
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: const Text('Simpan Lokasi', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepCircle(String step, bool isActive) {
    return Container(
      width: 28, height: 28,
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFF16A34A) : Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: isActive ? const Color(0xFF16A34A) : const Color(0xFFD1D5DB)),
      ),
      child: Center(
        child: Text(step, style: TextStyle(color: isActive ? Colors.white : const Color(0xFF6B7280), fontSize: 12, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildStepLine(bool isActive) {
    return Container(
      width: 40, height: 2,
      color: isActive ? const Color(0xFF16A34A) : const Color(0xFFD1D5DB),
    );
  }
}