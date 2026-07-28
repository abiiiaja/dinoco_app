import 'package:flutter/material.dart';
import 'pilih_peran_screen.dart';

class BuatAlamatScreen extends StatefulWidget {
  const BuatAlamatScreen({super.key});

  @override
  State<BuatAlamatScreen> createState() => _BuatAlamatScreenState();
}

class _BuatAlamatScreenState extends State<BuatAlamatScreen> {
  final TextEditingController _alamatController = TextEditingController();

  @override
  void dispose() {
    _alamatController.dispose();
    super.dispose();
  }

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
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1), child: Container(color: const Color(0xFFE5E7EB), height: 1)),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Indikator Langkah ---
            Padding(
              padding: const EdgeInsets.only(top: 16, bottom: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildStep(1, 'Profil', true), _buildLine(true),
                  _buildStep(2, 'Alamat', true), _buildLine(false),
                  _buildStep(3, 'Peran', false),
                ],
              ),
            ),

            // --- Peta (Dummy Map) ---
            Container(
              margin: const EdgeInsets.all(16),
              height: 200,
              decoration: BoxDecoration(color: const Color(0xFFEAE6DF), borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFE5E7EB))),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned(top: 20, left: 20, child: Container(width: 80, height: 60, color: const Color(0xFFC8E8B0))),
                  Positioned(bottom: 20, right: 20, child: Container(width: 100, height: 80, color: const Color(0xFFC8E8B0))),
                  Positioned(top: 20, right: 40, child: Container(width: 50, height: 50, color: const Color(0xFFD6D0C8))),
                  
                  Container(
                    width: 50, height: 50,
                    decoration: BoxDecoration(color: const Color(0xFF16A34A).withOpacity(0.2), shape: BoxShape.circle),
                    child: const Icon(Icons.location_on, color: Color(0xFF16A34A), size: 36),
                  ),

                  Positioned(
                    bottom: 16,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(color: Colors.white.withOpacity(0.95), borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8)]),
                      child: const Row(
                        children: [
                          Icon(Icons.push_pin, size: 14, color: Color(0xFFD97706)),
                          SizedBox(width: 6),
                          Text('Geser peta untuk menyesuaikan pin', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Color(0xFF1A2E1D))),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // --- Status GPS ---
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(color: const Color(0xFFDCFCE7), borderRadius: BorderRadius.circular(10)),
              child: const Row(
                children: [
                  Icon(Icons.gps_fixed, size: 16, color: Color(0xFF15803D)),
                  SizedBox(width: 8),
                  Text('GPS aktif · Koordinat terdeteksi otomatis', style: TextStyle(fontSize: 12, color: Color(0xFF15803D), fontWeight: FontWeight.w500)),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // --- Form Input Alamat ---
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text('Nama Alamat (Privat)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF1A2E1D))),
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
                  hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 14),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF16A34A), width: 1.5)),
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(left: 16, right: 16, top: 8),
              child: Text('🔒 Nama ini hanya terlihat oleh kamu, tidak ditampilkan ke pengguna lain', style: TextStyle(fontSize: 11, color: Color(0xFF6B7280))),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: Color(0xFFE5E7EB)))),
        child: ElevatedButton(
          onPressed: () {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const PilihPeranScreen()));
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF16A34A),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            elevation: 0,
          ),
          child: const Text('Simpan Lokasi', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  Widget _buildStep(int step, String label, bool isActive) {
    return Column(
      children: [
        Container(
          width: 24, height: 24,
          decoration: BoxDecoration(color: isActive ? const Color(0xFF16A34A) : const Color(0xFFE5E7EB), shape: BoxShape.circle),
          child: Center(child: Text(step.toString(), style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: isActive ? Colors.white : const Color(0xFF6B7280)))),
        ),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: isActive ? const Color(0xFF16A34A) : const Color(0xFF6B7280))),
      ],
    );
  }

  Widget _buildLine(bool isActive) {
    return Container(width: 40, height: 2, margin: const EdgeInsets.only(bottom: 16, left: 8, right: 8), color: isActive ? const Color(0xFF16A34A) : const Color(0xFFE5E7EB));
  }
}