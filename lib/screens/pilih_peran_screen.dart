import 'package:flutter/material.dart';
import '../widgets/bottom_nav_penyedia.dart';
import '../widgets/bottom_nav_penampung.dart';
import '../globals.dart'; 

class PilihPeranScreen extends StatefulWidget {
  const PilihPeranScreen({super.key});

  @override
  State<PilihPeranScreen> createState() => _PilihPeranScreenState();
}

class _PilihPeranScreenState extends State<PilihPeranScreen> {
  String? _selectedRole;

  void _simpanDanMasuk(Widget targetScreen) {
    if (alamatSementara.isNotEmpty) {
      globalAlamatList.add(alamatSementara);
      alamatSementara = ''; 
    }
    
    // 🔥 SIMPAN PERAN YANG DIPILIH KE GLOBAL
    if (_selectedRole != null) {
      globalPeran = _selectedRole!;
    }
    
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => targetScreen),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0FDF4),
      appBar: AppBar(
        title: const Text('Pilih Peran', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1A2E1D))),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: Color(0xFF1A2E1D)),
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1.0), child: Container(color: const Color(0xFFE5E7EB), height: 1.0)),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
                    _buildStepLine(true),
                    _buildStepItem('3', 'Peran', true),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              
              const Text('Bagaimana kamu ingin menggunakan Dinoco?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A2E1D))),
              const SizedBox(height: 8),
              const Text('Kamu bebas mengganti peran ini kapan saja melalui menu Profil.', style: TextStyle(fontSize: 13, color: Color(0xFF6B7280))),
              const SizedBox(height: 24),

              _buildRoleCard(
                title: 'Penyedia Sampah',
                description: 'Saya ingin membuang sampah organik agar dimanfaatkan oleh orang lain.',
                icon: Icons.eco,
                isSelected: _selectedRole == 'Penyedia',
                onTap: () => setState(() => _selectedRole = 'Penyedia'),
              ),
              const SizedBox(height: 16),

              _buildRoleCard(
                title: 'Penampung Sampah',
                description: 'Saya mencari sampah organik untuk keperluan kompos, pakan ternak, atau daur ulang.',
                icon: Icons.recycling,
                isSelected: _selectedRole == 'Penampung',
                onTap: () => setState(() => _selectedRole = 'Penampung'),
              ),
              
              const Spacer(),
              
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _selectedRole != null
                      ? () {
                          if (_selectedRole == 'Penyedia') {
                            _simpanDanMasuk(const BottomNavPenyedia());
                          } else {
                            _simpanDanMasuk(const BottomNavPenampung());
                          }
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF16A34A), disabledBackgroundColor: const Color(0xFFE5E7EB),
                    foregroundColor: Colors.white, disabledForegroundColor: const Color(0xFF9CA3AF),
                    padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), elevation: 0,
                  ),
                  child: const Text('Mulai Gunakan Aplikasi', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRoleCard({required String title, required String description, required IconData icon, required bool isSelected, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFDCFCE7) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isSelected ? const Color(0xFF16A34A) : const Color(0xFFE5E7EB), width: isSelected ? 1.5 : 1.0),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: isSelected ? const Color(0xFF16A34A) : const Color(0xFFF3F4F6), shape: BoxShape.circle),
              child: Icon(icon, color: isSelected ? Colors.white : const Color(0xFF9CA3AF), size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: isSelected ? const Color(0xFF15803D) : const Color(0xFF1A2E1D))),
                  const SizedBox(height: 6),
                  Text(description, style: TextStyle(fontSize: 12, color: isSelected ? const Color(0xFF166534) : const Color(0xFF6B7280))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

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
    return Container(width: 30, height: 2, margin: const EdgeInsets.only(top: 13, left: 8, right: 8), color: isActive ? const Color(0xFF16A34A) : const Color(0xFFE5E7EB));
  }
}