import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DriverAuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<void> login(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> register(String email, String password, String name) async {
    final cred = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    await _firestore.collection('drivers').doc(cred.user!.uid).set({
      'id': cred.user!.uid,
      'email': email,
      'name': name,
      'photoUrl': '',
      'isOnline': false,
      'isAvailable': false,
      'lat': 0.0,
      'lng': 0.0,
      'activeOrders': 0,
      'rating': 5.0,
    });
  }

  Future<void> logout() async {
    final uid = _auth.currentUser?.uid;
    if (uid != null) {
      try {
        await _firestore.collection('drivers').doc(uid).set({
          'isOnline': false,
          'isAvailable': false,
          'lastUpdated': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      } catch (_) {
        // Best-effort presence flush; sign out regardless.
      }
    }
    await _auth.signOut();
  }
}
