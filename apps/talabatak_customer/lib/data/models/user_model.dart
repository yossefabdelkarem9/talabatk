import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/user_entity.dart';
import '../../core/constants/app_constants.dart';

/// Data model representing a Talabatak user document in Firestore.
///
/// Extends [UserEntity] to add Firestore serialization/deserialization.
/// All data-layer concerns (JSON, Timestamps, Firestore types) are
/// isolated here — the domain layer only sees [UserEntity].
class UserModel extends UserEntity {
  const UserModel({
    required super.uid,
    super.name,
    super.phone,
    super.email,
    super.photoUrl,
    required super.role,
    required super.isActive,
    required super.isBlocked,
    super.isEmailVerified = false,
    super.createdAt,
    super.updatedAt,
    super.lastLogin,
    this.fcmToken,
  });

  /// FCM push notification token — data-layer concern, not in domain entity
  final String? fcmToken;

  // ─── Factory Constructors ─────────────────────────────────────────

  /// Create a [UserModel] from a Firestore document snapshot.
  factory UserModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data() ?? {};
    return UserModel(
      uid: snapshot.id,
      name: data['name'] as String?,
      phone: data['phone'] as String?,
      email: data['email'] as String?,
      photoUrl: data['photoUrl'] as String?,
      role: data['role'] as String? ?? AppConstants.roleCustomer,
      isActive: data['isActive'] as bool? ?? true,
      isBlocked: data['isBlocked'] as bool? ?? false,
      isEmailVerified: false, // Populated by AuthRepositoryImpl
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
      lastLogin: (data['lastLogin'] as Timestamp?)?.toDate(),
      fcmToken: data['fcmToken'] as String?,
    );
  }

  /// Create a [UserModel] from a plain [Map] (e.g., from [FirestoreService]).
  factory UserModel.fromMap(String uid, Map<String, dynamic> data) {
    return UserModel(
      uid: uid,
      name: data['name'] as String?,
      phone: data['phone'] as String?,
      email: data['email'] as String?,
      photoUrl: data['photoUrl'] as String?,
      role: data['role'] as String? ?? AppConstants.roleCustomer,
      isActive: data['isActive'] as bool? ?? true,
      isBlocked: data['isBlocked'] as bool? ?? false,
      isEmailVerified: false, // Populated by AuthRepositoryImpl
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
      lastLogin: (data['lastLogin'] as Timestamp?)?.toDate(),
      fcmToken: data['fcmToken'] as String?,
    );
  }

  /// Create a new [UserModel] for a first-time sign-up.
  factory UserModel.newUser({
    required String uid,
    String? phone,
    String? email,
    String? name,
    String? photoUrl,
    String role = AppConstants.roleCustomer,
  }) {
    return UserModel(
      uid: uid,
      name: name,
      phone: phone,
      email: email,
      photoUrl: photoUrl,
      role: role,
      isActive: true,
      isBlocked: false,
      isEmailVerified: false,
    );
  }

  // ─── Serialization ────────────────────────────────────────────────

  /// Serialize to Firestore-compatible map (for create/update operations).
  Map<String, dynamic> toFirestore() {
    final data = <String, dynamic>{
      'uid': uid,
      'role': role,
      'isActive': isActive,
      'isBlocked': isBlocked,
    };
    if (name != null) data['name'] = name;
    if (phone != null) data['phone'] = phone;
    if (email != null) data['email'] = email;
    if (photoUrl != null) data['photoUrl'] = photoUrl;
    return data;
  }

  /// Serialize for a new user document (includes server timestamps).
  Map<String, dynamic> toNewUserFirestore() {
    return {
      ...toFirestore(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'lastLogin': FieldValue.serverTimestamp(),
    };
  }

  /// Fields to update on every sign-in.
  static Map<String, dynamic> lastLoginUpdate() => {
        'lastLogin': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

  /// Fields to update when profile is completed.
  Map<String, dynamic> toProfileUpdateFirestore() {
    final data = <String, dynamic>{
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (name != null) data['name'] = name;
    if (email != null) data['email'] = email;
    if (photoUrl != null) data['photoUrl'] = photoUrl;
    return data;
  }

  // ─── Convert to Domain Entity ─────────────────────────────────────

  /// Return this as a pure [UserEntity] (strips data-layer fields).
  UserEntity toEntity() => UserEntity(
        uid: uid,
        name: name,
        phone: phone,
        email: email,
        photoUrl: photoUrl,
        role: role,
        isActive: isActive,
        isBlocked: isBlocked,
        isEmailVerified: isEmailVerified,
        createdAt: createdAt,
        updatedAt: updatedAt,
        lastLogin: lastLogin,
      );

  // ─── CopyWith ─────────────────────────────────────────────────────
  @override
  UserModel copyWith({
    String? uid,
    String? name,
    String? phone,
    String? email,
    String? photoUrl,
    String? role,
    bool? isActive,
    bool? isBlocked,
    bool? isEmailVerified,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastLogin,
    String? fcmToken,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      isBlocked: isBlocked ?? this.isBlocked,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastLogin: lastLogin ?? this.lastLogin,
      fcmToken: fcmToken ?? this.fcmToken,
    );
  }

  @override
  List<Object?> get props => [...super.props, fcmToken];
}
