import 'dart:async';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' show ClientException;

import '../../features/admin/domain/admin_models.dart';
import '../../features/donations/data/photo_processing.dart';
import '../../features/donations/data/photo_storage.dart';
import '../../features/reservations/domain/reservation.dart';
import '../../features/reviews/domain/review.dart';
import '../l10n/l10n.dart';
import 'offline_exception.dart';

/// Turns any error into one short, friendly, translated sentence for the user.
/// The technical details go to the console, and only in debug builds: this is the one
/// place the app logs errors, because every error shown to a user passes through here.
String friendlyError(AppLocalizations l10n, Object error) {
  if (kDebugMode) debugPrint('[Error] $error');

  if (error is TimeoutException || error is SocketException || error is ClientException || error is OfflineException) {
    return l10n.errorNoInternet;
  }
  if (error is ReservationException) {
    return switch (error.problem) {
      ReservationProblem.taken => l10n.errorReservationTaken,
      ReservationProblem.expired => l10n.errorDonationExpired,
      ReservationProblem.notFound => l10n.errorReservationNotFound,
      ReservationProblem.tooSoon => l10n.errorReservationTooSoon,
      ReservationProblem.changed => l10n.errorReservationChanged,
    };
  }
  if (error is ReviewException) {
    return switch (error.problem) {
      ReviewProblem.notCompleted => l10n.reviewNotCompleted,
      ReviewProblem.alreadyRated => l10n.alreadyReviewed,
      ReviewProblem.notYours => l10n.errorForbidden,
    };
  }
  if (error is AdminException) {
    return switch (error.problem) {
      AdminProblem.cantSuspendSelf => l10n.cantSuspendSelf,
      AdminProblem.alreadyRemoved => l10n.donationAlreadyRemoved,
      AdminProblem.notFound => l10n.errorDonationNotFound,
    };
  }
  if (error is PhotoTooBigException) return l10n.photoTooBig(maxPhotoBytes ~/ (1024 * 1024));
  if (error is PhotoUnreadableException) return l10n.photoUnreadable;
  if (error is PhotoTypeException) return l10n.photoWrongType;
  if (error is PhotoUploadException) return l10n.photoUploadFailed;

  if (error is GoogleSignInException) {
    return switch (error.code) {
      GoogleSignInExceptionCode.clientConfigurationError ||
      GoogleSignInExceptionCode.providerConfigurationError => l10n.errorGoogleNotConfigured,
      _ => l10n.errorGoogleFailed,
    };
  }

  // FirebaseAuthException is a FirebaseException too, so it is checked first.
  if (error is FirebaseAuthException) {
    return switch (error.code) {
      // Newer projects answer "invalid-credential" for both cases on purpose,
      // so nobody can find out which emails have an account.
      'invalid-credential' ||
      'wrong-password' ||
      'user-not-found' ||
      'INVALID_LOGIN_CREDENTIALS' => l10n.errorInvalidCredentials,
      'email-already-in-use' || 'credential-already-in-use' => l10n.errorEmailTaken,
      'weak-password' => l10n.errorWeakPassword,
      'invalid-email' => l10n.emailInvalid,
      'network-request-failed' => l10n.errorNoInternet,
      'too-many-requests' => l10n.errorTooManyRequests,
      'user-disabled' => l10n.errorAccountDisabled,
      'operation-not-allowed' => l10n.errorMethodDisabled,
      'requires-recent-login' => l10n.errorRecentLogin,
      // Android sometimes reports a lost connection as "unknown" with a network message.
      _ when _looksOffline(error.message) => l10n.errorNoInternet,
      _ => l10n.errorGeneric,
    };
  }

  if (error is FirebaseException) {
    return switch (error.code) {
      'unavailable' || 'deadline-exceeded' || 'network-request-failed' => l10n.errorNoInternet,
      'permission-denied' => l10n.errorForbidden,
      // Firestore "not-found" (updating a document that was deleted meanwhile).
      'not-found' when error.plugin == 'cloud_firestore' => l10n.errorDonationNotFound,
      _ when _looksOffline(error.message) => l10n.errorNoInternet,
      _ => l10n.errorGeneric,
    };
  }

  return l10n.errorGeneric;
}

final _offlineHints = RegExp(
  r'failed to connect|unable to resolve host|network|timed? ?out|unreachable|connection',
  caseSensitive: false,
);

/// Firebase often reports a lost connection with a general code, so we read the message.
bool _looksOffline(String? message) => message != null && _offlineHints.hasMatch(message);

/// True when Firestore refused the request because of the security rules.
bool isPermissionDenied(Object error) => error is FirebaseException && error.code == 'permission-denied';
