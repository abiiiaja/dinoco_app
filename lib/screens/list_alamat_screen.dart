import 'package:flutter/material.dart';
import 'buat_alamat_baru_screen.dart'; 
import '../globals.dart'; 

class ListAlamatScreen extends StatefulWidget {
  const ListAlamatScreen({super.key});

  @override
  State<ListAlamatScreen> createState() => _ListAlamatScreenState();
}

class _ListAlamatScreenState extends State<ListAlamatScreen> {
  // Menyimpan index alamat yang sedang dipilih (default: 0 / alamat pertama)
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0FDF4),
      appBar: AppBar(
        title: const Text('Daftar Alamat Saya', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1A2E1D))),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: Color(0xFF1A2E1D)),
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1.0), child: Container(color: const Color(0xFFE5E7EB), height: 1.0)),
      ),
      body: globalAlamatList.isEmpty
          ? const Center(child: Text('Belum ada alamat tersimpan.', style: TextStyle(color: Color(0xFF6B7280))))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: globalAlamatList.length,
              itemBuilder: (context, index) {
                final namaAlamat = globalAlamatList[index];
                final bool isSelected = _selectedIndex == index;

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedIndex = index; // Pindah pilihan centang ke alamat ini
                    });
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      // Ubah warna latar & garis tepi kalau dipilih
                      color: isSelected ? const Color(0xFFF0FDF4) : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: isSelected ? const Color(0xFF16A34A) : const Color(0xFFE5E7EB)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40, height: 40,
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xFFDCFCE7) : const Color(0xFFF3F4F6), 
                            borderRadius: BorderRadius.circular(10)
                          ),
                          child: Icon(Icons.location_on, color: isSelected ? const Color(0xFF16A34A) : const Color(0xFF9CA3AF)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                namaAlamat, // Menampilkan nama alamat sesuai ketikan
                                style: TextStyle(
                                  fontSize: 14, 
                                  fontWeight: FontWeight.bold, 
                                  color: isSelected ? const Color(0xFF1A2E1D) : const Color(0xFF4B5563)
                                )
                              ),
                              const SizedBox(height: 4),
                              const Text('Titik koordinat telah diatur', style: TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
                            ],
                          ),
                        ),
                        // Indikator bulat seperti opsi pilihan ganda
                        Icon(
                          isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked, 
                          color: isSelected ? const Color(0xFF16A34A) : const Color(0xFFD1D5DB), 
                          size: 22
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: Color(0xFFE5E7EB)))),
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () async {
              await Navigator.push(context, MaterialPageRoute(builder: (context) => const BuatAlamatBaruScreen()));
              setState(() {}); 
            },
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Tambah Alamat Baru', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF16A34A),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 0,
            ),
          ),
        ),
      ),
    );
  }
}