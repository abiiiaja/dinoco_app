import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'buat_alamat_screen.dart';

class LengkapiProfilScreen extends StatefulWidget {
  const LengkapiProfilScreen({super.key});

  @override
  State<LengkapiProfilScreen> createState() => _LengkapiProfilScreenState();
}

class _LengkapiProfilScreenState extends State<LengkapiProfilScreen> {
  late final TextEditingController _namaController;
  final TextEditingController _hpController = TextEditingController();
  final TextEditingController _tgController = TextEditingController();
  final TextEditingController _lineController = TextEditingController();

  bool _isSaving = false;

  User? get _currentUser => FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController(
      text: _currentUser?.displayName ?? '',
    );
  }

  @override
  void dispose() {
    _namaController.dispose();
    _hpController.dispose();
    _tgController.dispose();
    _lineController.dispose();
    super.dispose();
  }

  Future<void> _simpanProfil() async {
    // Validasi Nama Wajib Diisi
    if (_namaController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama lengkap wajib diisi!')),
      );
      return;
    }

    if (_hpController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nomor HP wajib diisi (untuk WhatsApp)')),
      );
      return;
    }

    // MEMASTIKAN KITA MENGAMBIL UID RESMI DARI FIREBASE AUTHENTICATION
    final User? currentUser = FirebaseAuth.instance.currentUser;
    final uid = currentUser?.uid;

    if (uid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Sesi login Authentication belum siap, coba login ulang',
          ),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      // Menyimpan data menggunakan UID resmi Authentication ke Firestore
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'nama': _namaController.text.trim(),
        'photo_url': currentUser?.photoURL ?? '',
        'nomor_hp': _hpController.text.trim(),
        'telegram_id': _tgController.text.trim().isEmpty
            ? null
            : _tgController.text.trim(),
        'line_id': _lineController.text.trim().isEmpty
            ? null
            : _lineController.text.trim(),
      }, SetOptions(merge: true));

      debugPrint(
        "==== PROFIL BERHASIL DISIMPAN KE FIRESTORE DENGAN UID RESMI: $uid ====",
      );

      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const BuatAlamatScreen()),
        );
      }
    } catch (e) {
      debugPrint("==== GAGAL MENYIMPAN PROFIL: $e ====");
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal menyimpan profil: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fotoUrl = _currentUser?.photoURL;

    return Scaffold(
      backgroundColor: const Color(0xFFF0FDF4),
      appBar: AppBar(
        title: const Text(
          'Lengkapi Profil',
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
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Column(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: const Color(0xFF16A34A),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(
                            0xFF16A34A,
                          ).withValues(alpha: 0.25),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: fotoUrl != null && fotoUrl.isNotEmpty
                          ? Image.network(
                              fotoUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  _buildInitialAvatar(),
                            )
                          : _buildInitialAvatar(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Foto dari akun Google · tidak dapat diubah',
                    style: TextStyle(fontSize: 12, color: Color(0xFF9CA3AF)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            _buildInputLabel('Nama Lengkap *'),
            TextFormField(
              controller: _namaController,
              decoration: _inputDecoration('Nama kamu'),
            ),
            const SizedBox(height: 16),

            _buildInputLabel('Nomor HP *'),
            const Text(
              '📱 Wajib terdaftar WhatsApp',
              style: TextStyle(
                fontSize: 11,
                color: Color(0xFF16A34A),
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            TextFormField(
              controller: _hpController,
              keyboardType: TextInputType.phone,
              decoration: _inputDecoration('6281XXXXXXXXX'),
            ),
            const SizedBox(height: 16),

            _buildInputLabel('Telegram (Opsional)'),
            TextFormField(
              controller: _tgController,
              decoration: _inputDecoration('username telegram'),
            ),
            const SizedBox(height: 16),

            _buildInputLabel('Line (Opsional)'),
            TextFormField(
              controller: _lineController,
              decoration: _inputDecoration('line id'),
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
          onPressed: _isSaving ? null : _simpanProfil,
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
                  'Simpan & Lanjutkan',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
        ),
      ),
    );
  }

  Widget _buildInitialAvatar() {
    final initial = (_currentUser?.displayName?.isNotEmpty ?? false)
        ? _currentUser!.displayName![0].toUpperCase()
        : '?';
    return Center(
      child: Text(
        initial,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: 24,
        ),
      ),
    );
  }

  Widget _buildInputLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: Color(0xFF1A2E1D),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      filled: true,
      fillColor: const Color(0xFFF9FAFB),
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 14),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFF16A34A), width: 1.5),
      ),
    );
  }
}
