import 'package:flutter/material.dart';
import 'buat_alamat_screen.dart';

class LengkapiProfilScreen extends StatefulWidget {
  const LengkapiProfilScreen({super.key});

  @override
  State<LengkapiProfilScreen> createState() => _LengkapiProfilScreenState();
}

class _LengkapiProfilScreenState extends State<LengkapiProfilScreen> {
  final TextEditingController _namaController = TextEditingController(text: 'Andi Pratama');
  final TextEditingController _hpController = TextEditingController();
  final TextEditingController _telegramController = TextEditingController();
  final TextEditingController _lineController = TextEditingController();

  @override
  void dispose() {
    _namaController.dispose();
    _hpController.dispose();
    _telegramController.dispose();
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
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1.0), child: Container(color: const Color(0xFFE5E7EB), height: 1.0)),
      ),
      // Menggunakan ValueListenableBuilder agar hanya bagian tombol dan avatar yang merender ulang secara efisien tanpa nge-frame
      body: ValueListenableBuilder(
        valueListenable: _namaController,
        builder: (context, namaValue, child) {
          return ValueListenableBuilder(
            valueListenable: _hpController,
            builder: (context, hpValue, child2) {
              final String nama = _namaController.text.trim();
              final String hp = _hpController.text.trim();
              
              final bool isValid = nama.isNotEmpty && hp.isNotEmpty;
              final String inisial = nama.isNotEmpty ? nama[0].toUpperCase() : 'A';

              return SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 10),
                      Center(
                        child: Column(
                          children: [
                            Container(
                              width: 72, height: 72,
                              decoration: BoxDecoration(
                                color: const Color(0xFF16A34A), 
                                shape: BoxShape.circle, 
                                boxShadow: [BoxShadow(color: const Color(0xFF16A34A).withOpacity(0.25), blurRadius: 12, offset: const Offset(0, 4))]
                              ),
                              child: Center(
                                child: Text(
                                  inisial, 
                                  style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text('Inisial otomatis mengikuti Nama Lengkap', style: TextStyle(fontSize: 11, color: Color(0xFF6B7280))),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      _buildFieldLabel('Nama Lengkap *'),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _namaController,
                        autocorrect: false,
                        enableSuggestions: false,
                        decoration: _inputDecoration('Masukkan nama lengkap'),
                      ),
                      const SizedBox(height: 16),

                      _buildFieldLabel('Nomor HP *'),
                      const SizedBox(height: 2),
                      const Text('📱 Wajib terdaftar WhatsApp', style: TextStyle(fontSize: 11, color: Color(0xFF15803D), fontWeight: FontWeight.w500)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _hpController,
                        keyboardType: TextInputType.phone,
                        autocorrect: false,
                        enableSuggestions: false,
                        decoration: _inputDecoration('Cth: 081234567890'),
                      ),
                      const SizedBox(height: 16),

                      _buildFieldLabel('Telegram ID (Opsional)'),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _telegramController,
                        autocorrect: false,
                        enableSuggestions: false,
                        decoration: _inputDecoration('@username'),
                      ),
                      const SizedBox(height: 16),

                      _buildFieldLabel('Line ID (Opsional)'),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _lineController,
                        autocorrect: false,
                        enableSuggestions: false,
                        decoration: _inputDecoration('Line ID'),
                      ),
                      const SizedBox(height: 24),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: isValid
                              ? () {
                                  Navigator.push(context, MaterialPageRoute(builder: (context) => const BuatAlamatScreen()));
                                }
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF16A34A),
                            disabledBackgroundColor: const Color(0xFFE5E7EB), 
                            foregroundColor: Colors.white,
                            disabledForegroundColor: const Color(0xFF9CA3AF), 
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            elevation: 0,
                          ),
                          child: const Text('Simpan & Lanjutkan', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF1A2E1D)));
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      filled: true,
      fillColor: Colors.white,
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 13),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF16A34A))),
    );
  }
}