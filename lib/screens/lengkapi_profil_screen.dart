import 'package:flutter/material.dart';
import 'buat_alamat_screen.dart';
import '../globals.dart'; 

class LengkapiProfilScreen extends StatefulWidget {
  const LengkapiProfilScreen({super.key});

  @override
  State<LengkapiProfilScreen> createState() => _LengkapiProfilScreenState();
}

class _LengkapiProfilScreenState extends State<LengkapiProfilScreen> {
  late final TextEditingController _namaController = TextEditingController(text: globalNama);
  late final TextEditingController _hpController = TextEditingController(text: globalHp == '+62 812 3456 7890' ? '' : globalHp);
  late final TextEditingController _telegramController = TextEditingController(text: globalTelegram == '@andi_pratama' ? '' : globalTelegram);
  late final TextEditingController _lineController = TextEditingController(text: globalLine == 'andi_prtm' ? '' : globalLine);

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
                      // --- Stepper Step 1 ---
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE5E7EB))),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildStepItem('1', 'Profil', true),
                            _buildStepLine(false),
                            _buildStepItem('2', 'Alamat', false),
                            _buildStepLine(false),
                            _buildStepItem('3', 'Peran', false),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      Center(
                        child: Column(
                          children: [
                            Container(
                              width: 72, height: 72,
                              decoration: BoxDecoration(color: const Color(0xFF16A34A), shape: BoxShape.circle, boxShadow: [BoxShadow(color: const Color(0xFF16A34A).withOpacity(0.25), blurRadius: 12, offset: const Offset(0, 4))]),
                              child: Center(child: Text(inisial, style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800))),
                            ),
                            const SizedBox(height: 8),
                            const Text('Inisial otomatis mengikuti Nama Lengkap', style: TextStyle(fontSize: 11, color: Color(0xFF6B7280))),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      _buildFieldLabel('Nama Lengkap *'),
                      const SizedBox(height: 6),
                      TextField(controller: _namaController, autocorrect: false, enableSuggestions: false, decoration: _inputDecoration('Masukkan nama lengkap')),
                      const SizedBox(height: 16),

                      _buildFieldLabel('Nomor HP *'),
                      const SizedBox(height: 2),
                      const Text('📱 Wajib terdaftar WhatsApp', style: TextStyle(fontSize: 11, color: Color(0xFF15803D), fontWeight: FontWeight.w500)),
                      const SizedBox(height: 6),
                      TextField(controller: _hpController, keyboardType: TextInputType.phone, autocorrect: false, enableSuggestions: false, decoration: _inputDecoration('Cth: 081234567890')),
                      const SizedBox(height: 16),

                      _buildFieldLabel('Telegram ID (Opsional)'),
                      const SizedBox(height: 6),
                      TextField(controller: _telegramController, autocorrect: false, enableSuggestions: false, decoration: _inputDecoration('@username')),
                      const SizedBox(height: 16),

                      _buildFieldLabel('Line ID (Opsional)'),
                      const SizedBox(height: 6),
                      TextField(controller: _lineController, autocorrect: false, enableSuggestions: false, decoration: _inputDecoration('Line ID')),
                      const SizedBox(height: 24),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: isValid
                              ? () {
                                  globalNama = _namaController.text.trim();
                                  globalHp = _hpController.text.trim();
                                  globalTelegram = _telegramController.text.trim();
                                  globalLine = _lineController.text.trim();
                                  Navigator.push(context, MaterialPageRoute(builder: (context) => const BuatAlamatScreen()));
                                }
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF16A34A), disabledBackgroundColor: const Color(0xFFE5E7EB), 
                            foregroundColor: Colors.white, disabledForegroundColor: const Color(0xFF9CA3AF), 
                            padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), elevation: 0,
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
      filled: true, fillColor: Colors.white, hintText: hint, hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 13),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF16A34A))),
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