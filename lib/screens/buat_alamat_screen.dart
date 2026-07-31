import 'package:flutter/material.dart';
import 'pilih_peran_screen.dart';
import '../globals.dart'; 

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
    if (mounted) setState(() {});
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Stepper Step 2 ---
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE5E7EB))),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStepItem('1', 'Profil', true),
                  _buildStepLine(true),
                  _buildStepItem('2', 'Alamat', true),
                  _buildStepLine(false),
                  _buildStepItem('3', 'Peran', false),
                ],
              ),
            ),
            const SizedBox(height: 16),
            
            // --- Mock Maps ---
            Container(
              height: 180, width: double.infinity,
              decoration: BoxDecoration(color: const Color(0xFFE2E8F0), borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFCBD5E1))),
              child: const Stack(
                children: [
                  Center(child: Text('🗺️ [ Peta Lokasi ]', style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.bold, fontSize: 13))),
                  Center(child: Icon(Icons.location_pin, color: Color(0xFFDC2626), size: 40)),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // --- Input Nama Alamat ---
            const Text('Nama Alamat (Privat)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF1A2E1D))),
            const SizedBox(height: 8),
            TextField(
              controller: _namaAlamatController,
              decoration: InputDecoration(
                filled: true, fillColor: Colors.white, 
                hintText: 'Cth: Rumah / Kantor',
                hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 13),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF16A34A))),
              ),
            ),
            const SizedBox(height: 30),

            // --- Tombol Lanjut (TIDAK LANGSUNG SIMPAN KE DAFTAR) ---
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isFormValid
                    ? () {
                        // 🔥 SIMPAN SEMENTARA DULU, BELUM MASUK DAFTAR ALAMAT
                        alamatSementara = _namaAlamatController.text.trim();
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const PilihPeranScreen()));
                      }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF16A34A), disabledBackgroundColor: const Color(0xFFE5E7EB), 
                  foregroundColor: Colors.white, disabledForegroundColor: const Color(0xFF9CA3AF), 
                  padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), elevation: 0,
                ),
                child: const Text('Lanjutkan', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Widget Stepper UI ---
  Widget _buildStepItem(String step, String label, bool isActive) {
    return Column(
      children: [
        Container(
          width: 28, height: 28,
          decoration: BoxDecoration(color: isActive ? const Color(0xFF16A34A) : const Color(0xFFF3F4F6), shape: BoxShape.circle),
          child: Center(child: Text(step, style: TextStyle(color: isActive ? Colors.white : const Color(0xFF9CA3AF), fontSize: 12, fontWeight: FontWeight.bold))),
        ),
        const SizedBox(height: 6),
        Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: isActive ? const Color(0xFF16A34A) : const Color(0xFF9CA3AF))),
      ],
    );
  }

  Widget _buildStepLine(bool isActive) {
    return Container(
      width: 30, height: 2,
      margin: const EdgeInsets.only(top: 13, left: 8, right: 8),
      color: isActive ? const Color(0xFF16A34A) : const Color(0xFFE5E7EB),
    );
  }
}