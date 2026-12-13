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
    );
  }

  final String uid;
  final String name;
  final UserRole role;
  final UserStatus status;
  final int ratingTotal;
  final int ratingCount;

  bool get isSuspended => status == UserStatus.suspended;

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
  const PrivateProfile({required this.email, this.phone, this.address});

  factory PrivateProfile.fromMap(Map<String, dynamic> data) => PrivateProfile(
    email: data['email'] as String? ?? '',
    phone: data['phone'] as String?,
    address: data['address'] as String?,
  );

  final String email;
  final String? phone;
  final String? address;
}
