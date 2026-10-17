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
    final data = merchant.toJson();
    await docRef.set(data);

    // Marketplace convention: the customer app browses `restaurants/{id}`,
    // so the merchant's storefront lives at restaurants/{merchantDocId}.
    await _firestore.collection('restaurants').doc(docRef.id).set({
      'name': merchant.storeName,
      'description': merchant.description,
      'logoUrl': merchant.logo,
      'rating': 4.5,
      'reviewsCount': 0,
      'deliveryFee': 15.0,
      'minimumOrder': 30.0,
      'estimatedDeliveryMinutes': 30,
      'categoryIds': <String>[],
      'isOpen': merchant.isOpen,
      'latitude': merchant.latitude,
      'longitude': merchant.longitude,
      'address': merchant.address,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateMerchantStatus(String merchantId, bool isOpen) async {
    await _firestore.collection('merchants').doc(merchantId).update({'isOpen': isOpen});
    // Keep the storefront in sync with the toggle in the header.
    await _firestore.collection('restaurants').doc(merchantId).update({'isOpen': isOpen});
  }

  Future<void> logout() => _auth.signOut();
}
