import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/l10n/l10n.dart';

/// Google Maps directions to a point (opens the Maps app, or the browser).
Uri directionsUri(double lat, double lng) => Uri.parse('https://www.google.com/maps/dir/?api=1&destination=$lat,$lng');

/// "tel:+20100…" with spaces and brackets removed. Opens the dialer only; the person
/// presses Call there, so the app needs no phone permission.
Uri phoneUri(String phone) => Uri(scheme: 'tel', path: phone.replaceAll(RegExp(r'[^0-9+]'), ''));

/// Opens the directions, or says that no app could open them.
Future<void> openDirections(BuildContext context, double lat, double lng) =>
    _open(context, directionsUri(lat, lng), context.l10n.mapsOpenFailed);

/// Opens the dialer with the number typed in.
Future<void> openDialer(BuildContext context, String phone) => _open(context, phoneUri(phone), context.l10n.callFailed);

/// Some phones have no maps or phone app: show a message, never crash.
Future<void> _open(BuildContext context, Uri uri, String failedMessage) async {
  final messenger = ScaffoldMessenger.of(context);
  var ok = false;
  try {
    ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {}
  if (!ok) messenger.showSnackBar(SnackBar(content: Text(failedMessage)));
}
