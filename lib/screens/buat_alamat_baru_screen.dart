import 'package:flutter/material.dart';
import '../globals.dart'; 

class BuatAlamatBaruScreen extends StatefulWidget {
  const BuatAlamatBaruScreen({super.key});

  @override
  State<BuatAlamatBaruScreen> createState() => _BuatAlamatBaruScreenState();
}

class _BuatAlamatBaruScreenState extends State<BuatAlamatBaruScreen> {
  final TextEditingController _namaAlamatController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _namaAlamatController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _namaAlamatController.dispose();
    super.dispose();
  }

  bool get _isFormValid => _namaAlamatController.text.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0FDF4),
      appBar: AppBar(
        title: const Text('Buat Alamat Baru', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1A2E1D))),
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
            // --- Mock Maps ---
            Container(
              height: 180, width: double.infinity,
              decoration: BoxDecoration(color: const Color(0xFFE2E8F0), borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFCBD5E1))),
              child: const Stack(
                children: [
                  Center(child: Text('🗺️ [ Peta Lokasi Baru ]', style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.bold, fontSize: 13))),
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
                hintText: 'Cth: Rumah / Kantor', // <-- Tulisan ini sudah diubah sesuai permintaan
                hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 13),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF16A34A))),
              ),
            ),
            const SizedBox(height: 30),

            // --- Tombol Simpan Lokasi Baru ---
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isFormValid
                    ? () {
                        // Tambahkan alamat baru ke globals
                        globalAlamatList.add(_namaAlamatController.text.trim());
                        Navigator.pop(context, true); 
                      }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF16A34A), disabledBackgroundColor: const Color(0xFFE5E7EB), 
                  foregroundColor: Colors.white, disabledForegroundColor: const Color(0xFF9CA3AF), 
                  padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), elevation: 0,
                ),
                child: const Text('Simpan Alamat', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}