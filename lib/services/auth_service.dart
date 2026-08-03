import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;
    await _googleSignIn.initialize(
      serverClientId:
          '642051034282-kctimpppc5i6ci5h7lv9k9lloc4rnmiq.apps.googleusercontent.com',
    );
    _isInitialized = true;
  }

  Future<({User? user, bool isNewUser, String peranTerakhir})>
  signInWithGoogle() async {
    try {
      await initialize();

      // 1. Membuka jendela pop-up Google Sign-In
      final GoogleSignInAccount googleUser = await _googleSignIn.authenticate();
      final GoogleSignInAuthentication googleAuth = googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      // 2. WAJIB DI-AWAIT: Memasukkan kredensial ke Firebase Authentication
      final UserCredential userCredential = await _auth.signInWithCredential(
        credential,
      );

      // 3. Ambil objek user resmi dari Authentication
      final User? user = userCredential.user;

      if (user == null) {
        debugPrint("==== ERROR: Firebase Auth gagal menghasilkan User! ====");
        return (user: null, isNewUser: false, peranTerakhir: 'Penyedia');
      }

      debugPrint("==== SUKSES MASUK AUTHENTICATION. UID: ${user.uid} ====");

      // 4. Setelah Auth dipastikan ada, baru cek database
      final detail = await cekAkunDetail(user.uid);

      if (user.photoURL != null) {
        await _firestore.collection('users').doc(user.uid).set({
          'photo_url': user.photoURL,
        }, SetOptions(merge: true));
      }

      return (
        user: user,
        isNewUser: detail.isNewUser,
        peranTerakhir: detail.peranTerakhir,
      );
    } catch (e) {
      debugPrint("DEBUG AUTH SignIn Error: $e");
      return (user: null, isNewUser: false, peranTerakhir: 'Penyedia');
    }
  }

  Future<({bool isNewUser, String peranTerakhir})> cekAkunDetail(
    String uid,
  ) async {
    try {
      final DocumentSnapshot userDoc = await _firestore
          .collection('users')
          .doc(uid)
          .get();

      if (!userDoc.exists) {
        debugPrint(
          "==== DEBUG AUTH: Dokumen tidak ditemukan di Firestore! Ini pasti dianggap akun baru. ====",
        );
        return (isNewUser: true, peranTerakhir: 'Penyedia');
      }

      final data = userDoc.data() as Map<String, dynamic>? ?? {};
      debugPrint("==== DEBUG AUTH: Dokumen ditemukan! Isi data: $data ====");

      final bool isProfilLengkap =
          data.containsKey('nama') && data['nama'].toString().trim().isNotEmpty;

      if (!isProfilLengkap) {
        debugPrint(
          "==== DEBUG AUTH: Field 'nama' kosong atau tidak ada. Dilempar ke Lengkapi Profil. ====",
        );
        return (isNewUser: true, peranTerakhir: 'Penyedia');
      }

      final String peran = (data['peran_terakhir'] as String?) ?? 'Penyedia';
      debugPrint(
        "==== DEBUG AUTH: Profil LENGKAP. User ini adalah pemain LAMA dengan peran: $peran ====",
      );

      return (isNewUser: false, peranTerakhir: peran);
    } catch (e) {
      debugPrint("==== DEBUG AUTH Error di cekAkunDetail: $e ====");
      return (isNewUser: false, peranTerakhir: 'Penyedia');
    }
  }

  Future<bool> cekAkunBaru(String uid) async {
    final detail = await cekAkunDetail(uid);
    return detail.isNewUser;
  }

  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
      await _auth.signOut();
      debugPrint("==== Berhasil Logout ====");
    } catch (e) {
      debugPrint("==== Error saat Logout: $e ====");
    }
  }
}
