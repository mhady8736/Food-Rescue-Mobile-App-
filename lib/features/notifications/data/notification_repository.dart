import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/firebase/firebase_providers.dart';
import '../domain/app_notification.dart';

/// Reads `notifications/{id}` for the signed-in person, live, and marks them read.
/// The notifications themselves are written by the reservation steps (11.3).
class NotificationRepository {
  NotificationRepository(this._db);

  final FirebaseFirestore _db;

  static const writeTimeout = Duration(seconds: 15);

  /// The list shows the newest 100 (index: userId + createdAt desc).
  static const listLimit = 100;

  CollectionReference<Map<String, dynamic>> get _col => _db.collection('notifications');

  Query<Map<String, dynamic>> _unread(String uid) =>
      _col.where('userId', isEqualTo: uid).where('isRead', isEqualTo: false);

  Stream<List<AppNotification>> watchAll(String uid) => _col
      .where('userId', isEqualTo: uid)
      .orderBy('createdAt', descending: true)
      .limit(listLimit)
      .snapshots()
      .map((snap) => [for (final doc in snap.docs) ?AppNotification.fromMap(doc.id, doc.data())]);

  /// How many are unread, live (the badge on the bottom bar).
  Stream<int> watchUnreadCount(String uid) => _unread(uid).snapshots().map((snap) => snap.size);

  Future<void> markRead(String id) => _col.doc(id).update({'isRead': true}).timeout(writeTimeout);

  /// One batch (at most 500 writes; nobody has that many unread).
  Future<void> markAllRead(String uid) async {
    final snap = await _unread(uid).limit(500).get();
    if (snap.docs.isEmpty) return;
    final batch = _db.batch();
    for (final doc in snap.docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    await batch.commit().timeout(writeTimeout);
  }
}

/// Reads, marks and deletes. Creating is done by the action that causes the notification.
final notificationRepositoryProvider = Provider<NotificationRepository>(
  (ref) => NotificationRepository(ref.watch(firestoreProvider)),
);
