import 'package:equatable/equatable.dart';

/// Pure domain entity for an authenticated user.
/// Has zero dependency on Flutter, Firebase, or any data layer.
class UserEntity extends Equatable {
  const UserEntity({
    required this.uid,
    this.name,
    this.phone,
    this.email,
    this.photoUrl,
    required this.role,
    required this.isActive,
    required this.isBlocked,
    required this.isEmailVerified,
    this.createdAt,
    this.updatedAt,
    this.lastLogin,
  });

  final String uid;
  final String? name;
  final String? phone;
  final String? email;
  final String? photoUrl;
  final String role;
  final bool isActive;
  final bool isBlocked;
  final bool isEmailVerified;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? lastLogin;

  // ─── Domain Logic ─────────────────────────────────────────────────

  /// True if the user has completed their profile (name is required).
  bool get isProfileComplete =>
      name != null && name!.trim().length >= 2;

  /// True if the user registered with email but hasn't verified it yet.
  bool get needsEmailVerification => email != null && email!.isNotEmpty && !isEmailVerified;

  /// True if the user account is accessible (active and not blocked).
  bool get canAccess => isActive && !isBlocked;

  // ─── Role Checks ──────────────────────────────────────────────────
  bool get isCustomer => role == 'customer';
  bool get isDriver => role == 'driver';
  bool get isAdmin => role == 'admin';
  bool get isStore => role == 'store';

  // ─── Display Helpers ──────────────────────────────────────────────

  /// Best available display name (name → email prefix → phone → 'مستخدم')
  String get displayName {
    if (name != null && name!.trim().isNotEmpty) return name!.trim();
    if (email != null && email!.contains('@')) return email!.split('@').first;
    if (phone != null && phone!.isNotEmpty) return phone!;
    return 'مستخدم';
  }

  /// Initials for avatar fallback (up to 2 characters)
  String get initials {
    final dn = displayName;
    final parts = dn.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return dn.substring(0, dn.length.clamp(1, 2)).toUpperCase();
  }

  // ─── Value Equality ───────────────────────────────────────────────
  @override
  List<Object?> get props => [
        uid,
        name,
        phone,
        email,
        photoUrl,
        role,
        isActive,
        isBlocked,
        isEmailVerified,
        createdAt,
        updatedAt,
        lastLogin,
      ];

  // ─── CopyWith ─────────────────────────────────────────────────────
  UserEntity copyWith({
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
  }) {
    return UserEntity(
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
    );
  }

  @override
  String toString() =>
      'UserEntity(uid: $uid, name: $name, role: $role, isProfileComplete: $isProfileComplete)';
}
