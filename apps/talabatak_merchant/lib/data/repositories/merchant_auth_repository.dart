import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/merchant_model.dart';

class MerchantAuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<void> login(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> register(String email, String password) async {
    await _auth.createUserWithEmailAndPassword(email: email, password: password);
    // Note: Store onboarding is done separately after registration
  }

  Future<MerchantModel?> getMerchantProfile() async {
    final user = _auth.currentUser;
    if (user == null) return null;

    final query = await _firestore.collection('merchants').where('ownerUid', isEqualTo: user.uid).limit(1).get();
    if (query.docs.isEmpty) return null;

    return MerchantModel.fromJson(query.docs.first.data(), query.docs.first.id);
  }

  Future<void> completeOnboarding(MerchantModel merchant) async {
    final docRef = _firestore.collection('merchants').doc(); // Auto ID for merchant
    await docRef.set(merchant.toJson());
  }

  Future<void> updateMerchantStatus(String merchantId, bool isOpen) async {
    await _firestore.collection('merchants').doc(merchantId).update({'isOpen': isOpen});
  }

  Future<void> logout() => _auth.signOut();
}
