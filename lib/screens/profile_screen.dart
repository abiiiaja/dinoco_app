import 'package:flutter/material.dart';
import 'login_screen.dart';
import 'list_alamat_screen.dart';
import '../widgets/bottom_nav_penyedia.dart';
import '../widgets/bottom_nav_penampung.dart';
import '../globals.dart'; 

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  
  void _tampilkanDialogEdit(String judul, String nilaiAwal, Function(String) saatDisimpan) {
    TextEditingController editController = TextEditingController(text: nilaiAwal);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text('Edit $judul', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1A2E1D))),
          content: TextField(
            controller: editController,
            decoration: InputDecoration(
              hintText: 'Masukkan $judul baru',
              filled: true, fillColor: const Color(0xFFF9FAFB),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF16A34A))),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal', style: TextStyle(color: Color(0xFF6B7280)))),
            ElevatedButton(
              onPressed: () {
                saatDisimpan(editController.text.trim());
                setState(() {}); 
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF16A34A), elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
              child: const Text('Simpan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  void _tampilkanBottomSheetPeran() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Ganti Peran Aktif', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A2E1D))),
              const SizedBox(height: 8),
              const Text('Pilih peran yang ingin kamu gunakan saat ini.', style: TextStyle(fontSize: 13, color: Color(0xFF6B7280))),
              const SizedBox(height: 20),
              
              _buildPilihanPeranSheet('Penyedia', Icons.eco, 'Penyedia Sampah'),
              const SizedBox(height: 12),
              _buildPilihanPeranSheet('Penampung', Icons.recycling, 'Penampung Sampah'),
              const SizedBox(height: 10),
            ],
          ),
        );
      }
    );
  }

  Widget _buildPilihanPeranSheet(String namaPeran, IconData icon, String title) {
    bool isSelected = globalPeran == namaPeran;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () {
        Navigator.pop(context); 
        if (globalPeran != namaPeran) {
          setState(() { globalPeran = namaPeran; }); 
          
          if (namaPeran == 'Penyedia') {
            Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const BottomNavPenyedia()), (route) => false);
          } else {
            Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const BottomNavPenampung()), (route) => false);
          }
        }
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFDCFCE7) : Colors.white,
          border: Border.all(color: isSelected ? const Color(0xFF16A34A) : const Color(0xFFE5E7EB), width: isSelected ? 1.5 : 1),
          borderRadius: BorderRadius.circular(12)
        ),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? const Color(0xFF15803D) : const Color(0xFF9CA3AF)),
            const SizedBox(width: 12),
            Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: isSelected ? const Color(0xFF15803D) : const Color(0xFF1A2E1D))),
            const Spacer(),
            if (isSelected) const Icon(Icons.check_circle, color: Color(0xFF16A34A), size: 20)
          ],
        )
      )
    );
  }

  @override
  Widget build(BuildContext context) {
    String inisial = globalNama.isNotEmpty ? globalNama[0].toUpperCase() : '?';

    return Scaffold(
      backgroundColor: const Color(0xFFF0FDF4),
      appBar: AppBar(
        title: const Text('Profil', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1A2E1D))),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1.0), child: Container(color: const Color(0xFFE5E7EB), height: 1.0)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const SizedBox(height: 10),
            Center(
              child: Column(
                children: [
                  Container(
                    width: 72, height: 72,
                    decoration: BoxDecoration(color: const Color(0xFF16A34A), shape: BoxShape.circle, boxShadow: [BoxShadow(color: const Color(0xFF16A34A).withOpacity(0.25), blurRadius: 12, offset: const Offset(0, 4))]),
                    child: Center(child: Text(inisial, style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800))),
                  ),
                  const SizedBox(height: 10),
                  Text(globalNama.isNotEmpty ? globalNama : 'Nama Pengguna', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1A2E1D))),
                  const SizedBox(height: 4),
                  const Text('user@email.com', style: TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
                ],
              ),
            ),
            const SizedBox(height: 24),

            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE5E7EB))),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Peran Aktif', style: TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: const Color(0xFFDCFCE7), borderRadius: BorderRadius.circular(20)),
                        child: Text(globalPeran, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF15803D))),
                      ),
                    ],
                  ),
                  ElevatedButton.icon(
                    onPressed: _tampilkanBottomSheetPeran,
                    icon: const Icon(Icons.swap_horiz, size: 16, color: Color(0xFF15803D)),
                    label: const Text('Ganti Peran', style: TextStyle(color: Color(0xFF15803D))),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFDCFCE7),
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            Container(
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE5E7EB))),
              child: Column(
                children: [
                  _ContactTile(label: '📱 Nomor HP (WA)', value: globalHp.isNotEmpty ? globalHp : 'Belum diisi', isLast: false, onEdit: () => _tampilkanDialogEdit('Nomor HP', globalHp, (baru) => globalHp = baru)),
                  _ContactTile(label: '✈️ Telegram', value: globalTelegram.isNotEmpty ? globalTelegram : 'Belum diisi', isLast: false, onEdit: () => _tampilkanDialogEdit('Telegram', globalTelegram, (baru) => globalTelegram = baru)),
                  _ContactTile(label: '🟢 Line ID', value: globalLine.isNotEmpty ? globalLine : 'Belum diisi', isLast: true, onEdit: () => _tampilkanDialogEdit('Line ID', globalLine, (baru) => globalLine = baru)),
                ],
              ),
            ),
            const SizedBox(height: 12),

            _buildNavButton(context, '📍 Daftar Alamat Saya', const ListAlamatScreen()),
            
            // Tombol "Pengaturan Akun" sudah dihapus dari sini

            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (context) => const LoginScreen()), (route) => false);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFEE2E2), elevation: 0, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Keluar', style: TextStyle(color: Color(0xFFDC2626), fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavButton(BuildContext context, String title, Widget? targetScreen) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE5E7EB))),
      child: ListTile(
        title: Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF1A2E1D))),
        trailing: const Icon(Icons.chevron_right, color: Color(0xFF9CA3AF)),
        onTap: () {
          if (targetScreen != null) {
            Navigator.push(context, MaterialPageRoute(builder: (context) => targetScreen));
          }
        },
      ),
    );
  }
}

class _ContactTile extends StatelessWidget {
  final String label, value;
  final bool isLast;
  final VoidCallback onEdit;
  
  const _ContactTile({required this.label, required this.value, required this.isLast, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(border: isLast ? null : const Border(bottom: BorderSide(color: Color(0xFFE5E7EB)))),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF6B7280))),
                const SizedBox(height: 2),
                Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: value == 'Belum diisi' ? const Color(0xFF9CA3AF) : const Color(0xFF1A2E1D))),
              ],
            ),
          ),
          GestureDetector(
            onTap: onEdit,
            child: Container(
              width: 32, height: 32,
              decoration: BoxDecoration(color: const Color(0xFFF9FAFB), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFE5E7EB))),
              child: const Icon(Icons.edit, size: 16, color: Color(0xFF16A34A)), 
            ),
          ),
        ],
      ),
    );
  }
}