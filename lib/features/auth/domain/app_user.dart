import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/geo/geo.dart';

/// Account types. Chosen once at sign-up (donor or receiver); `admin` is only
/// ever set by the admin script (docs/data-model.md, section 11.1).
enum UserRole {
  donor,
  receiver,
  admin;

  /// The roles a person may pick for themselves.
  static const selectable = [donor, receiver];

  static UserRole? tryParse(Object? value) {
    for (final role in values) {
      if (role.name == value) return role;
    }
    return null;
  }
}

/// A suspended user keeps their data, but the rules don't let them donate, reserve or rate.
enum UserStatus {
  active,
  suspended;

  static UserStatus parse(Object? value) => value == 'suspended' ? suspended : active;
}

/// The public profile in `users/{uid}`.
class AppUser {
  const AppUser({
    required this.uid,
    required this.name,
    required this.role,
    required this.status,
    this.ratingTotal = 0,
    this.ratingCount = 0,
    this.createdAt,
  });

  factory AppUser.fromMap(String uid, Map<String, dynamic> data) {
    return AppUser(
      uid: uid,
      name: data['name'] as String? ?? '',
      // An unknown value should never happen (the rules forbid it). Fall back to the
      // role with the fewest powers.
      role: UserRole.tryParse(data['role']) ?? UserRole.receiver,
      status: UserStatus.parse(data['status']),
      ratingTotal: (data['ratingTotal'] as num?)?.toInt() ?? 0,
      ratingCount: (data['ratingCount'] as num?)?.toInt() ?? 0,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  final String uid;
  final String name;
  final UserRole role;
  final UserStatus status;
  final int ratingTotal;
  final int ratingCount;

  /// "Member since" on the public profile. null for a moment right after sign-up.
  final DateTime? createdAt;

  bool get isSuspended => status == UserStatus.suspended;

  /// Average stars (1-5), or null before the first review. Worked out here, never stored
  /// (section 2: the rules can check a total and a count, not an average).
  double? get ratingAverage => ratingCount == 0 ? null : ratingTotal / ratingCount;

  @override
  bool operator ==(Object other) =>
      other is AppUser &&
      other.uid == uid &&
      other.name == name &&
      other.role == role &&
      other.status == status &&
      other.ratingTotal == ratingTotal &&
      other.ratingCount == ratingCount;

  @override
  int get hashCode => Object.hash(uid, name, role, status, ratingTotal, ratingCount);
}

/// The private data in `users/{uid}/private/profile` (only the owner and admins can read it).
class PrivateProfile {
  const PrivateProfile({required this.email, this.phone, this.address, this.location});

  factory PrivateProfile.fromMap(Map<String, dynamic> data) {
    final loc = data['location'];
    return PrivateProfile(
      email: data['email'] as String? ?? '',
      phone: data['phone'] as String?,
      address: data['address'] as String?,
      location: loc is GeoPoint ? GeoPoint2(loc.latitude, loc.longitude) : null,
    );
  }

  final String email;
  final String? phone;
  final String? address;

  /// The saved "my location": the default point for "food near me".
  final GeoPoint2? location;
}

/// Limits for the profile form (same as the website and firestore.rules).
abstract final class ProfileLimits {
  static const phoneMax = 30;
  static const addressMax = 300;
}
