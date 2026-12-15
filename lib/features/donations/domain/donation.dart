import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/geo/geo.dart';

/// The food types a donor can pick. Stored in English (the `wire` value), shown
/// translated. Same list as the website's FOOD_TYPES (lib/donation-rules.ts).
enum FoodType {
  cookedMeals('cooked_meals'),
  bakery('bakery'),
  fruitsVegetables('fruits_vegetables'),
  dairy('dairy'),
  meatPoultry('meat_poultry'),
  cannedGoods('canned_goods'),
  dryGoods('dry_goods'),
  beverages('beverages'),
  other('other');

  const FoodType(this.wire);

  final String wire;

  static FoodType? tryParse(Object? value) {
    for (final t in values) {
      if (t.wire == value) return t;
    }
    return null;
  }
}

/// The units a quantity can be in (website: UNITS). The wire value is the name.
enum DonationUnit {
  meals,
  portions,
  kg,
  pieces,
  boxes,
  bags,
  liters;

  static DonationUnit? tryParse(Object? value) {
    for (final u in values) {
      if (u.name == value) return u;
    }
    return null;
  }
}

/// `removed` is set by an admin only.
enum DonationStatus {
  available,
  reserved,
  completed,
  expired,
  removed;

  static DonationStatus tryParse(Object? value) =>
      values.firstWhere((s) => s.name == value, orElse: () => DonationStatus.removed);
}

/// Limits shared by the form, the rules (firestore.rules) and the website.
abstract final class DonationLimits {
  static const descriptionMin = 3;
  static const descriptionMax = 1000;
  static const quantityMax = 100000;
  static const addressMin = 3;
  static const addressMax = 300;
  static const notesMax = 500;
}

/// What can be wrong with the three times (website: donationTimeErrors).
enum TimeError { expiryFuture, pickupEndAfterStart, pickupBeforeExpiry }

/// The time rules: expiry in the future, pickup start < pickup end <= expiry.
/// Returns the error for the `expiry` field and for the `pickupEnd` field (or null).
({TimeError? expiry, TimeError? pickupEnd}) checkDonationTimes({
  required DateTime expiry,
  required DateTime pickupStart,
  required DateTime pickupEnd,
  required DateTime now,
}) {
  final expiryError = expiry.isAfter(now) ? null : TimeError.expiryFuture;
  TimeError? endError;
  if (!pickupStart.isBefore(pickupEnd)) {
    endError = TimeError.pickupEndAfterStart;
  } else if (pickupEnd.isAfter(expiry)) {
    endError = TimeError.pickupBeforeExpiry;
  }
  return (expiry: expiryError, pickupEnd: endError);
}

/// One document of `donations/{id}` (docs/data-model.md, section 3).
class Donation {
  const Donation({
    required this.id,
    required this.donorId,
    required this.donorName,
    required this.foodType,
    required this.description,
    required this.quantity,
    required this.unit,
    required this.expiryTime,
    required this.pickupStart,
    required this.pickupEnd,
    required this.address,
    required this.location,
    required this.geohash,
    required this.status,
    this.imagePublicId,
    this.imageUrl,
    this.notes,
    this.activeReservationId,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String donorId;
  final String donorName;
  final FoodType foodType;
  final String description;
  final num quantity;
  final DonationUnit unit;

  /// The photo's id at the photo host (Cloudinary) and the link it is shown from.
  final String? imagePublicId;
  final String? imageUrl;
  final DateTime expiryTime;
  final DateTime pickupStart;
  final DateTime pickupEnd;
  final String address;
  final GeoPoint2 location;
  final String geohash;
  final String? notes;
  final DonationStatus status;
  final String? activeReservationId;

  /// null for a moment right after creating it (the server fills it in).
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// Returns null when the document is malformed, so one bad document can't break a list.
  static Donation? fromMap(String id, Map<String, dynamic> d) {
    final foodType = FoodType.tryParse(d['foodType']);
    final unit = DonationUnit.tryParse(d['unit']);
    final loc = d['location'];
    final expiry = d['expiryTime'], start = d['pickupStart'], end = d['pickupEnd'];
    if (foodType == null ||
        unit == null ||
        loc is! GeoPoint ||
        expiry is! Timestamp ||
        start is! Timestamp ||
        end is! Timestamp ||
        d['quantity'] is! num) {
      return null;
    }
    return Donation(
      id: id,
      donorId: d['donorId'] as String? ?? '',
      donorName: d['donorName'] as String? ?? '',
      foodType: foodType,
      description: d['description'] as String? ?? '',
      quantity: d['quantity'] as num,
      unit: unit,
      imagePublicId: d['imagePublicId'] as String?,
      imageUrl: d['imageUrl'] as String?,
      expiryTime: expiry.toDate(),
      pickupStart: start.toDate(),
      pickupEnd: end.toDate(),
      address: d['address'] as String? ?? '',
      location: GeoPoint2(loc.latitude, loc.longitude),
      geohash: d['geohash'] as String? ?? '',
      notes: d['notes'] as String?,
      status: DonationStatus.tryParse(d['status']),
      activeReservationId: d['activeReservationId'] as String?,
      createdAt: (d['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (d['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  bool get hasPhoto => imageUrl != null && imageUrl!.isNotEmpty;

  /// The status a person should see. Nobody runs a job that marks old donations
  /// `expired`, so `available` past its expiry time simply means expired (section 11.5).
  DonationStatus statusAt(DateTime now) =>
      status == DonationStatus.available && !expiryTime.isAfter(now) ? DonationStatus.expired : status;

  /// Website rule: a donation can be edited only while it is available.
  bool canEditAt(DateTime now) => statusAt(now) == DonationStatus.available && activeReservationId == null;

  /// Website rule: it can be deleted unless it is reserved (or has an active reservation).
  bool canDeleteAt(DateTime now) =>
      activeReservationId == null &&
      const {DonationStatus.available, DonationStatus.expired, DonationStatus.completed}.contains(statusAt(now));
}

/// What the donor typed in the form: everything except the ids, status and times
/// the server sets.
class DonationDraft {
  const DonationDraft({
    required this.foodType,
    required this.description,
    required this.quantity,
    required this.unit,
    required this.expiryTime,
    required this.pickupStart,
    required this.pickupEnd,
    required this.address,
    required this.location,
    this.notes,
  });

  final FoodType foodType;
  final String description;
  final num quantity;
  final DonationUnit unit;
  final DateTime expiryTime;
  final DateTime pickupStart;
  final DateTime pickupEnd;
  final String address;
  final GeoPoint2 location;
  final String? notes;

  /// The fields the donor may write, both when creating and when editing.
  Map<String, Object?> toEditableFields() {
    final trimmedNotes = notes?.trim();
    return {
      'foodType': foodType.wire,
      'description': description.trim(),
      'quantity': quantity,
      'unit': unit.name,
      'expiryTime': Timestamp.fromDate(expiryTime),
      'pickupStart': Timestamp.fromDate(pickupStart),
      'pickupEnd': Timestamp.fromDate(pickupEnd),
      'address': address.trim(),
      'location': GeoPoint(location.lat, location.lng),
      'geohash': encodeGeohash(location),
      'notes': (trimmedNotes == null || trimmedNotes.isEmpty) ? null : trimmedNotes,
    };
  }
}
