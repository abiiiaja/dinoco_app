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
  Future<({User? user, bool isNewUser, String peranTerakhir})>
  signInWithGoogle() async {
    try {
      await initialize();

      final GoogleSignInAccount googleUser = await _googleSignIn.authenticate();
      final GoogleSignInAuthentication googleAuth = googleUser.authentication;

      final AuthCredential credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential = await _auth.signInWithCredential(
        credential,
      );
      final User? user = userCredential.user;

      if (user == null)
        return (user: null, isNewUser: false, peranTerakhir: 'Penyedia');

      // Ambil data detail dari fungsi cekAkunDetail
      final detail = await cekAkunDetail(user.uid);

      return (
        user: user,
        isNewUser: detail.isNewUser,
        peranTerakhir: detail.peranTerakhir,
      );
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        print("User membatalkan login");
      } else {
        print("ERROR Google Sign In: ${e.code} - ${e.description}");
      }
      return (user: null, isNewUser: false, peranTerakhir: 'Penyedia');
    } catch (e) {
      print("ERROR: $e");
      return (user: null, isNewUser: false, peranTerakhir: 'Penyedia');
    }
  }

  // FUNGSI BARU: Mengecek apakah akun baru, sekaligus mengambil peran terakhir
  Future<({bool isNewUser, String peranTerakhir})> cekAkunDetail(
    String uid,
  ) async {
    final DocumentSnapshot userDoc = await _firestore
        .collection('users')
        .doc(uid)
        .get();

    if (!userDoc.exists) {
      return (isNewUser: true, peranTerakhir: 'Penyedia');
    } else {
      final data = userDoc.data() as Map<String, dynamic>;

      // PERBAIKAN: Memastikan data dibaca sebagai String, bukan dynamic
      final String peran = (data['peran_terakhir'] as String?) ?? 'Penyedia';

      return (isNewUser: false, peranTerakhir: peran);
    }
  }

  // Menjaga kompatibilitas jika masih ada yang memanggil cekAkunBaru()
  Future<bool> cekAkunBaru(String uid) async {
    final detail = await cekAkunDetail(uid);
    return detail.isNewUser;
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }
}
