import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/firebase/firebase_providers.dart';
import '../../../core/geo/geo.dart';
import '../../impact/data/impact_writes.dart';
import '../domain/donation.dart';
import 'photo_storage.dart';

/// Reads and writes `donations/{id}`. The rules in firestore.rules decide what is
/// allowed; the app only repeats the checks to show friendly messages.
class DonationRepository {
  DonationRepository(this._db);

  final FirebaseFirestore _db;

  /// Same timeout as the profile writes: the emulator or a bad network should not
  /// leave a spinner forever.
  static const writeTimeout = Duration(seconds: 15);

  /// The browse list can't be bigger than this (docs/data-model.md, section 7).
  static const browseLimit = 300;

  CollectionReference<Map<String, dynamic>> get _col => _db.collection('donations');

  /// A new id, made on the phone.
  String newId() => _col.doc().id;

  static List<Donation> _parse(QuerySnapshot<Map<String, dynamic>> snap) => [
    for (final doc in snap.docs) ?Donation.fromMap(doc.id, doc.data()),
  ];

  /// Available and not yet expired, soonest to expire first (index: status + expiryTime).
  /// `now` is fixed when the screen loads; cards also check the clock themselves.
  Future<List<Donation>> fetchAvailable(DateTime now) async {
    final snap = await _col
        .where('status', isEqualTo: DonationStatus.available.name)
        .where('expiryTime', isGreaterThan: Timestamp.fromDate(now))
        .orderBy('expiryTime')
        .limit(browseLimit)
        .get();
    return _parse(snap);
  }

  /// The donor's own donations, newest first (index: donorId + createdAt desc).
  Stream<List<Donation>> watchMine(String donorId) =>
      _col.where('donorId', isEqualTo: donorId).orderBy('createdAt', descending: true).snapshots().map(_parse);

  /// A donor's donations that can be reserved now, soonest to expire first (public profile).
  /// Index: donorId + status + expiryTime.
  Stream<List<Donation>> watchAvailableOf(String donorId, DateTime now) => _col
      .where('donorId', isEqualTo: donorId)
      .where('status', isEqualTo: DonationStatus.available.name)
      .where('expiryTime', isGreaterThan: Timestamp.fromDate(now))
      .orderBy('expiryTime')
      .limit(50)
      .snapshots()
      .map(_parse);

  Stream<Donation?> watchOne(String id) =>
      _col.doc(id).snapshots().map((doc) => doc.exists ? Donation.fromMap(doc.id, doc.data()!) : null);

  Future<void> create({
    required String id,
    required String donorId,
    required String donorName,
    required DonationDraft draft,
    UploadedPhoto? photo,
  }) {
    final fields = draft.toEditableFields();
    return (_db.batch()
          ..set(_col.doc(id), {
            'donorId': donorId,
            'donorName': donorName,
            ...fields,
            'imagePublicId': ?photo?.publicId,
            'imageUrl': ?photo?.url,
            'status': DonationStatus.available.name,
            'activeReservationId': null,
            'createdAt': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
          })
          // +1 for its food type and its area on the Impact page.
          ..setImpact(
            _db,
            ImpactWrites.posted(donationId: id, foodType: draft.foodType, geohash: encodeGeohash(draft.location)),
          ))
        .commit()
        .timeout(writeTimeout);
  }

  /// Saves the form. [photo] decides what happens to the photo fields:
  /// keep them, set new ones, or clear them.
  /// [previousFoodType] is the type before the edit: a new type moves its Impact count.
  Future<void> update(String id, DonationDraft draft, PhotoChange photo, {required FoodType previousFoodType}) {
    final batch = _db.batch()
      ..update(_col.doc(id), {
        ...draft.toEditableFields(),
        ...switch (photo) {
          KeepPhoto() => const <String, Object?>{},
          NewPhoto(:final photo) => {'imagePublicId': photo.publicId, 'imageUrl': photo.url},
          RemovedPhoto() => {'imagePublicId': FieldValue.delete(), 'imageUrl': FieldValue.delete()},
        },
        'updatedAt': FieldValue.serverTimestamp(),
      });
    if (draft.foodType != previousFoodType) {
      batch.setImpact(_db, ImpactWrites.retyped(donationId: id, from: previousFoodType, to: draft.foodType));
    }
    return batch.commit().timeout(writeTimeout);
  }

  /// Deletes it and takes it off the Impact page's food-type count.
  Future<void> delete(String id, FoodType foodType) =>
      (_db.batch()
            ..delete(_col.doc(id))
            ..setImpact(_db, ImpactWrites.gone(donationId: id, foodType: foodType, byAdmin: false)))
          .commit()
          .timeout(writeTimeout);
}

/// What an edit does to the photo.
sealed class PhotoChange {
  const PhotoChange();
}

/// The donor did not touch the photo: the saved link stays as it is.
class KeepPhoto extends PhotoChange {
  const KeepPhoto();
}

/// The donor picked a new photo: upload it first, then save its link.
class NewPhoto extends PhotoChange {
  const NewPhoto(this.photo);

  final UploadedPhoto photo;
}

/// The donor removed the photo: the food type photo is shown again.
class RemovedPhoto extends PhotoChange {
  const RemovedPhoto();
}

/// Reads and writes donations. It gets the photo storage, so it does not know Cloudinary.
final donationRepositoryProvider = Provider<DonationRepository>(
  (ref) => DonationRepository(ref.watch(firestoreProvider)),
);
