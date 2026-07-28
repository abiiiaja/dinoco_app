import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'home_screen.dart';

class LengkapiProfilScreenSementara extends StatelessWidget {
  const LengkapiProfilScreenSementara({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ElevatedButton(
          onPressed: () async {
            final uid = FirebaseAuth.instance.currentUser!.uid;
            // WAJIB: bikin dokumen di Firestore, minimal field dasar
            await FirebaseFirestore.instance.collection('users').doc(uid).set({
              'nama': FirebaseAuth.instance.currentUser?.displayName ?? '',
              'foto_profil': FirebaseAuth.instance.currentUser?.photoURL ?? '',
              'nomor_hp': '', // nanti diisi user beneran di form asli
              'telegram_id': null,
              'line_id': null,
            });

            // PENTING: navigasi MANUAL ke HomeScreen di sini
            // StreamBuilder TIDAK akan otomatis rebuild cuma karena Firestore berubah
            // (dia cuma dengar authStateChanges, bukan perubahan Firestore)
            if (context.mounted) {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (context) => const HomeScreen()),
              );
            }
          },
          child: const Text("Simpan Profil Sementara (dummy)"),
        ),
      ),
    );
  }
}
