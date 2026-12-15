import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/firebase/firebase_providers.dart';
import '../domain/impact_stats.dart';
import 'impact_writes.dart';

/// Reads the Impact numbers: ONE document read, for everyone (also logged out).
class ImpactRepository {
  ImpactRepository(this._db);

  final FirebaseFirestore _db;

  Future<ImpactStats> fetch() async {
    final snap = await impactDoc(_db).get();
    return ImpactStats.fromMap(snap.data());
  }
}

/// Works without an account too: the Impact page is public.
final impactRepositoryProvider = Provider<ImpactRepository>((ref) => ImpactRepository(ref.watch(firestoreProvider)));
