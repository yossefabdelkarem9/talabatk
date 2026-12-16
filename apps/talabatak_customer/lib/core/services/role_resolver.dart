import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:talabatak_customer/core/constants/app_constants.dart';
import 'package:talabatak_customer/core/logger/app_logger.dart';

/// Resolves the signed-in user's application role.
///
/// Resolution order (highest privilege first):
/// 1. `admin` custom claim  → [AppConstants.roleAdmin]
/// 2. `merchants` doc with ownerUid == uid → [AppConstants.roleMerchant]
/// 3. `drivers/{uid}` doc exists → [AppConstants.roleDriver]
/// 4. after all checks succeed with no match → [AppConstants.roleCustomer]
///
/// A failed permission/network check is not treated as a customer role; callers
/// must keep the routing gate closed and surface a retryable error.
class RoleResolver {
  const RoleResolver({
    required FirebaseAuth auth,
    required FirebaseFirestore firestore,
  }) : _auth = auth,
       _firestore = firestore;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  static const String _tag = 'RoleResolver';

  Future<String> resolve() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw RoleResolutionException(
        stage: 'authenticated-user',
        cause: StateError('No Firebase user is signed in.'),
      );
    }

    final uid = user.uid;

    // An unresolved admin claim must not silently downgrade an administrator.
    late final IdTokenResult token;
    try {
      token = await user.getIdTokenResult(true);
    } on FirebaseException catch (error, stackTrace) {
      AppLogger.error(
        'Admin claim check failed',
        tag: _tag,
        error: error,
        stackTrace: stackTrace,
      );
      throw RoleResolutionException(stage: 'admin-claim', cause: error);
    }
    if ((token.claims ?? const {})['admin'] == true) {
      AppLogger.info('Role resolved: admin (claim)', tag: _tag);
      return AppConstants.roleAdmin;
    }

    // ── Merchant owner ───────────────────────────────────────────
    try {
      final owned = await _firestore
          .collection('merchants')
          .where('ownerUid', isEqualTo: uid)
          .limit(1)
          .get();
      if (owned.docs.isNotEmpty) {
        AppLogger.info('Role resolved: merchant (ownerUid)', tag: _tag);
        return AppConstants.roleMerchant;
      }
    } on FirebaseException catch (error, stackTrace) {
      AppLogger.error(
        'Merchant ownership check failed',
        tag: _tag,
        error: error,
        stackTrace: stackTrace,
      );
      throw RoleResolutionException(stage: 'merchant-ownership', cause: error);
    }

    // ── Driver document ──────────────────────────────────────────
    try {
      final driver = await _firestore.collection('drivers').doc(uid).get();
      if (driver.exists) {
        AppLogger.info('Role resolved: driver (doc exists)', tag: _tag);
        return AppConstants.roleDriver;
      }
    } on FirebaseException catch (error, stackTrace) {
      AppLogger.error(
        'Driver doc check failed',
        tag: _tag,
        error: error,
        stackTrace: stackTrace,
      );
      throw RoleResolutionException(stage: 'driver-document', cause: error);
    }

    AppLogger.info('Role resolved: customer', tag: _tag);
    return AppConstants.roleCustomer;
  }
}

class RoleResolutionException implements Exception {
  const RoleResolutionException({required this.stage, required this.cause});

  final String stage;
  final Object cause;

  @override
  String toString() => 'Role resolution failed at $stage: $cause';
}
