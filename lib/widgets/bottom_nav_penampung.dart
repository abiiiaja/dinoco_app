import 'package:flutter/material.dart';
import '../screens/home_penampung_screen.dart';
import '../screens/klaim_saya_screen.dart';
import '../screens/profile_screen.dart';

class BottomNavPenampung extends StatefulWidget {
  const BottomNavPenampung({super.key});

  @override
  State<BottomNavPenampung> createState() => _BottomNavPenampungState();
}

class _BottomNavPenampungState extends State<BottomNavPenampung> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const HomePenampungScreen(),
    const KlaimSayaScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: Colors.grey.shade200)),
        ),
        child: BottomNavigationBar(
          backgroundColor: Colors.white,
          currentIndex: _selectedIndex,
          selectedItemColor: const Color(0xFF16A34A),
          unselectedItemColor: Colors.grey.shade400,
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          onTap: (index) => setState(() => _selectedIndex = index),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'Beranda'),
            BottomNavigationBarItem(icon: Icon(Icons.inventory_2_outlined), activeIcon: Icon(Icons.inventory_2), label: 'Klaim Saya'),
            BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'Profil'),
          ],
        ),
      ),
    );
  }
}