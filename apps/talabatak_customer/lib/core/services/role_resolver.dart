import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:talabatak_customer/core/constants/app_constants.dart';
import 'package:talabatak_customer/core/logger/app_logger.dart';

/// Resolves the signed-in user's application role.
///
/// ─── Resolution Order (highest privilege first) ───────────────────
/// 1. `admin` custom claim  → [AppConstants.roleAdmin]
/// 2. `merchants` doc with ownerUid == uid → [AppConstants.roleMerchant]
/// 3. `drivers/{uid}` doc exists → [AppConstants.roleDriver]
/// 4. fallback → [AppConstants.roleCustomer]
///
/// Every step is individually wrapped in try/catch — a permissions error
/// or Firestore outage must never crash the routing gate; the resolver
/// simply falls through to the next check and finally to `customer`.
///
/// The resolved role is stored on [AuthProvider] via [AuthProvider.setUserRole]
/// and consumed by [RouteGuard] (synchronous reads only — the resolver runs
/// exactly once per session during splash initialization).
class RoleResolver {
  const RoleResolver({
    required FirebaseAuth auth,
    required FirebaseFirestore firestore,
  })  : _auth = auth,
        _firestore = firestore;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  static const String _tag = 'RoleResolver';

  Future<String> resolve() async {
    final user = _auth.currentUser;
    if (user == null) return AppConstants.roleCustomer;

    final uid = user.uid;

    // ── 1. Admin claim ────────────────────────────────────────────
    try {
      final token = await user.getIdTokenResult(true);
      if ((token.claims ?? const {})['admin'] == true) {
        AppLogger.info('Role resolved: admin (claim)', tag: _tag);
        return AppConstants.roleAdmin;
      }
    } catch (e) {
      AppLogger.warning('Admin claim check failed: $e', tag: _tag);
    }

    // ── 2. Merchant owner ─────────────────────────────────────────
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
    } catch (e) {
      AppLogger.warning('Merchant ownership check failed: $e', tag: _tag);
    }

    // ── 3. Driver document ────────────────────────────────────────
    try {
      final driver = await _firestore.collection('drivers').doc(uid).get();
      if (driver.exists) {
        AppLogger.info('Role resolved: driver (doc exists)', tag: _tag);
        return AppConstants.roleDriver;
      }
    } catch (e) {
      AppLogger.warning('Driver doc check failed: $e', tag: _tag);
    }

    // ── 4. Fallback ───────────────────────────────────────────────
    AppLogger.info('Role resolved: customer (fallback)', tag: _tag);
    return AppConstants.roleCustomer;
  }
}
