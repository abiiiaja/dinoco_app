import 'package:flutter/material.dart';
import 'buat_alamat_screen.dart';

class LengkapiProfilScreen extends StatefulWidget {
  const LengkapiProfilScreen({super.key});

  @override
  State<LengkapiProfilScreen> createState() => _LengkapiProfilScreenState();
}

class _LengkapiProfilScreenState extends State<LengkapiProfilScreen> {
  // Controller untuk input (Bisa diketik manual di emulator)
  final TextEditingController _namaController = TextEditingController(text: 'Andi Pratama');
  final TextEditingController _hpController = TextEditingController(text: '');
  final TextEditingController _tgController = TextEditingController(text: '');
  final TextEditingController _lineController = TextEditingController(text: '');

  @override
  void dispose() {
    _namaController.dispose();
    _hpController.dispose();
    _tgController.dispose();
    _lineController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0FDF4),
      appBar: AppBar(
        title: const Text('Lengkapi Profil', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1A2E1D))),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: Color(0xFF1A2E1D)),
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1), child: Container(color: const Color(0xFFE5E7EB), height: 1)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Column(
                children: [
                  Container(
                    width: 72, height: 72,
                    decoration: BoxDecoration(color: const Color(0xFF16A34A), shape: BoxShape.circle, boxShadow: [BoxShadow(color: const Color(0xFF16A34A).withOpacity(0.25), blurRadius: 12, offset: const Offset(0, 4))]),
                    child: const Center(child: Text('AP', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 24))),
                  ),
                  const SizedBox(height: 12),
                  const Text('Foto dari akun Google · tidak dapat diubah', style: TextStyle(fontSize: 12, color: Color(0xFF9CA3AF))),
                ],
              ),
            ),
            const SizedBox(height: 30),

            _buildInputLabel('Nama Lengkap'),
            TextFormField(
              controller: _namaController,
              decoration: _inputDecoration('Nama kamu'),
            ),
            const SizedBox(height: 16),

            _buildInputLabel('Nomor HP *'),
            const Text('📱 Wajib terdaftar WhatsApp', style: TextStyle(fontSize: 11, color: Color(0xFF16A34A), fontWeight: FontWeight.w500)),
            const SizedBox(height: 4),
            TextFormField(
              controller: _hpController,
              keyboardType: TextInputType.phone,
              decoration: _inputDecoration('+62 812 3456 7890'),
            ),
            const SizedBox(height: 16),

            _buildInputLabel('Telegram ID (Opsional)'),
            TextFormField(controller: _tgController, decoration: _inputDecoration('@username')),
            const SizedBox(height: 16),

            _buildInputLabel('Line ID (Opsional)'),
            TextFormField(controller: _lineController, decoration: _inputDecoration('lineid_kamu')),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: Color(0xFFE5E7EB)))),
        child: ElevatedButton(
          onPressed: () {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const BuatAlamatScreen()));
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF16A34A),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            elevation: 0,
          ),
          child: const Text('Simpan & Lanjutkan', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  Widget _buildInputLabel(String text) {
    return Padding(padding: const EdgeInsets.only(bottom: 6), child: Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF1A2E1D))));
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      filled: true,
      fillColor: const Color(0xFFF9FAFB),
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 14),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF16A34A), width: 1.5)),
    );
  }
}