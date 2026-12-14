import 'package:cloud_firestore/cloud_firestore.dart';

import '../../auth/domain/app_user.dart';
import '../../donations/domain/donation.dart';
import '../domain/impact_stats.dart';

/// The public counters document of the Impact page.
DocumentReference<Map<String, dynamic>> impactDoc(FirebaseFirestore db) => db.collection('stats').doc('impact');

/// Writes one event's counters to `stats/impact` in a batch ([setImpact]).
extension ImpactBatch on WriteBatch {
  void setImpact(FirebaseFirestore db, Map<String, Object?> data) => set(impactDoc(db), data, ImpactWrites.merge);
}

/// Writes one event's counters to `stats/impact` in a transaction ([setImpact]).
extension ImpactTransaction on Transaction {
  Transaction setImpact(FirebaseFirestore db, Map<String, Object?> data) =>
      set(impactDoc(db), data, ImpactWrites.merge);
}

/// What each event adds to `stats/impact`. Every map is written in the SAME batch or
/// transaction as the event itself, so the numbers and the real data never disagree.
/// `event` names the event: the rules check that it really happens in that write and that
/// the numbers move by exactly it (firestore.rules, "stats/impact").
abstract final class ImpactWrites {
  /// Merge: the counters add up and the other counters stay as they are.
  static final merge = SetOptions(merge: true);

  /// The `event` map. It ALWAYS has all four keys (null when not used): a merge keeps the
  /// keys it is not given, so the `day` of the last pickup would otherwise stay inside the
  /// next event, and the rules refuse an event with keys that are not its own.
  /// (Not `mergeFields`: with it, an increment starts again from 0.)
  static Map<String, Object?> _event(String kind, String id, {String? day, String? area}) => {
    'kind': kind,
    'id': id,
    'day': day,
    'area': area,
  };

  /// A pickup is completed: +1 pickup, + its quantity in its own unit, +1 today.
  static Map<String, Object?> completed({
    required String reservationId,
    required DonationUnit unit,
    required num quantity,
    required DateTime now,
  }) {
    final day = '${dayNumber(now)}';
    return {
      'completedPickups': FieldValue.increment(1),
      'rescued': {
        unit.name: {'quantity': FieldValue.increment(quantity), 'pickups': FieldValue.increment(1)},
      },
      'byDay': {day: FieldValue.increment(1)},
      'event': _event('complete', reservationId, day: day),
    };
  }

  /// A new donation: +1 for its food type and its area.
  static Map<String, Object?> posted({
    required String donationId,
    required FoodType foodType,
    required String geohash,
  }) {
    final area = areaOf(geohash);
    return {
      'byFoodType': {foodType.wire: FieldValue.increment(1)},
      'areas': {area: FieldValue.increment(1)},
      'event': _event('post', donationId, area: area),
    };
  }

  /// The donor changed the food type.
  static Map<String, Object?> retyped({required String donationId, required FoodType from, required FoodType to}) => {
    'byFoodType': {from.wire: FieldValue.increment(-1), to.wire: FieldValue.increment(1)},
    'event': _event('retype', donationId),
  };

  /// The donor deleted it (`delete`) or an admin removed it (`remove`).
  static Map<String, Object?> gone({required String donationId, required FoodType foodType, required bool byAdmin}) => {
    'byFoodType': {foodType.wire: FieldValue.increment(-1)},
    'event': _event(byAdmin ? 'remove' : 'delete', donationId),
  };

  /// A new donor or receiver.
  static Map<String, Object?> joined({required String uid, required UserRole role}) => {
    _counter(role): FieldValue.increment(1),
    'event': _event('join', uid),
  };

  /// An admin suspended (-1) or re-activated (+1) a donor or receiver.
  static Map<String, Object?> statusChanged({required String uid, required UserRole role, required bool nowActive}) => {
    _counter(role): FieldValue.increment(nowActive ? 1 : -1),
    'event': _event('status', uid),
  };

  static String _counter(UserRole role) => role == UserRole.donor ? 'donors' : 'receivers';
}
