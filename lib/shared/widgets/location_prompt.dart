import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/geo/geo.dart';
import '../../core/l10n/l10n.dart';
import '../../core/location/location_service.dart';

/// Gets the phone's location the friendly way:
/// 1. Before Android's own permission popup, explain in our words why we ask.
/// 2. If location is blocked or the GPS is off, say so, with a button to the right
///    settings page.
///
/// Returns null when there is no location (the caller keeps working without it).
/// [quiet] skips the messages (used for the automatic attempt when a screen opens).
Future<GeoPoint2?> askForLocation(BuildContext context, WidgetRef ref, {bool quiet = false}) async {
  final service = ref.read(locationServiceProvider);
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);

  if (await service.needsPermissionPrompt()) {
    if (!context.mounted) return null;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.my_location),
        title: Text(l10n.locationWhyTitle),
        content: Text(l10n.locationWhyText),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.notNow)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.allow)),
        ],
      ),
    );
    if (ok != true) return null;
  }

  final result = await service.current();
  if (result.point != null) return result.point;
  if (quiet) return null;

  final (message, action) = switch (result.problem!) {
    LocationProblem.serviceOff => (l10n.locationServiceOff, service.openLocationSettings),
    LocationProblem.deniedForever => (l10n.locationDeniedForever, service.openAppSettings),
    LocationProblem.denied || LocationProblem.failed => (l10n.locationFailed, null),
  };
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 6),
        action: action == null ? null : SnackBarAction(label: l10n.openSettings, onPressed: action),
      ),
    );
  return null;
}
