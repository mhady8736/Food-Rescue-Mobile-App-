import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../geo/geo.dart';

/// Why we couldn't get a location (each has its own friendly message).
enum LocationProblem { serviceOff, denied, deniedForever, failed }

/// Either a point or the reason there is none.
class LocationResult {
  const LocationResult.found(GeoPoint2 this.point) : problem = null;
  const LocationResult.failed(LocationProblem this.problem) : point = null;

  final GeoPoint2? point;
  final LocationProblem? problem;
}

/// The phone's location, through the geolocator package. Used only on the phone:
/// it is never uploaded except as the pickup pin the donor chooses.
class LocationService {
  /// True when Android would show its permission popup now (not asked yet, or
  /// "deny" once). The app shows its own explanation first.
  Future<bool> needsPermissionPrompt() async => await Geolocator.checkPermission() == LocationPermission.denied;

  /// Gets the current position, asking for permission if [ask] is true.
  Future<LocationResult> current({bool ask = true}) async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return const LocationResult.failed(LocationProblem.serviceOff);
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied && ask) {
        permission = await Geolocator.requestPermission();
      }
      switch (permission) {
        case LocationPermission.denied:
          return const LocationResult.failed(LocationProblem.denied);
        case LocationPermission.deniedForever:
          return const LocationResult.failed(LocationProblem.deniedForever);
        case LocationPermission.whileInUse:
        case LocationPermission.always:
        case LocationPermission.unableToDetermine:
          break;
      }

      try {
        final p = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 15)),
        );
        return LocationResult.found(GeoPoint2(p.latitude, p.longitude));
      } on TimeoutException {
        // Indoors the GPS can be slow: the last known position is good enough here.
        final last = await Geolocator.getLastKnownPosition();
        if (last != null) return LocationResult.found(GeoPoint2(last.latitude, last.longitude));
        return const LocationResult.failed(LocationProblem.failed);
      }
    } catch (_) {
      return const LocationResult.failed(LocationProblem.failed);
    }
  }

  Future<void> openAppSettings() => Geolocator.openAppSettings();

  Future<void> openLocationSettings() => Geolocator.openLocationSettings();
}

/// A provider, so tests can replace the real GPS.
final locationServiceProvider = Provider<LocationService>((ref) => LocationService());
