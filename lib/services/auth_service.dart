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

    // MASUKKAN ID ANDA DI SINI
    await _googleSignIn.initialize(
      serverClientId:
          '642051034282-kctimpppc5i6ci5h7lv9k9lloc4rnmiq.apps.googleusercontent.com',
    );

    _isInitialized = true;
  }

  // Fungsi Login Google — sekarang mengembalikan info User DAN status baru/lama sekaligus
  Future<({User? user, bool isNewUser})> signInWithGoogle() async {
    try {
      await initialize(); // jaga-jaga kalau belum di-init

      // 1. Munculkan pop-up pemilihan akun Google
      final GoogleSignInAccount googleUser = await _googleSignIn.authenticate();

      // 2. Ambil token (sekarang SYNCHRONOUS, tanpa await)
      final GoogleSignInAuthentication googleAuth = googleUser.authentication;

      // 3. Buat kredensial Firebase
      final AuthCredential credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      // 4. Masuk ke Firebase Auth
      final UserCredential userCredential = await _auth.signInWithCredential(
        credential,
      );
      final User? user = userCredential.user;

      if (user == null) return (user: null, isNewUser: false);

      // 5. Cek akun baru vs lama — HANYA SEKALI di sini, hasilnya dikembalikan ke pemanggil
      final bool isNewUser = await cekAkunBaru(user.uid);

      return (user: user, isNewUser: isNewUser);
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        print("User membatalkan login");
      } else {
        print("ERROR Google Sign In: ${e.code} - ${e.description}");
      }
      return (user: null, isNewUser: false);
    } catch (e) {
      print("ERROR: $e");
      return (user: null, isNewUser: false);
    }
  }

  // Fungsi terpisah & REUSABLE — dipakai signInWithGoogle() DAN dipakai lagi
  // oleh Person 1 di StreamBuilder saat app dibuka ulang (sesi masih tersimpan)
  Future<bool> cekAkunBaru(String uid) async {
    final DocumentSnapshot userDoc = await _firestore
        .collection('users')
        .doc(uid)
        .get();
    return !userDoc.exists;
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }
}
