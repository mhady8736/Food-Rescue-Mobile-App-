import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The Firebase services, behind providers so tests can replace them.
final firebaseAuthProvider = Provider<FirebaseAuth>((ref) => FirebaseAuth.instance);

/// The database. Repositories get it from here, so tests can give them a fake one.
final firestoreProvider = Provider<FirebaseFirestore>((ref) => FirebaseFirestore.instance);
