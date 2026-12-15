import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/geo/geo.dart';
import '../../core/l10n/l10n.dart';
import '../../core/theme/app_colors.dart';

// TODO(production): before a public launch, move to a tile provider made for apps (MapTiler
// or Stadia Maps, both have a free plan). OSM's own servers may block a busy app without
// notice. Change [osmTileUrl] and the attribution (docs/data-model.md, section 14).

/// OpenStreetMap pieces shared by every map in the app (same tiles as the website).
///
/// No API key. OSM's tile servers ask apps to:
/// * send an identifying User-Agent (userAgentPackageName below);
/// * show "© OpenStreetMap contributors" on the map, linked to the copyright page;
/// * keep usage light.
const osmTileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
const osmMaxZoom = 19.0;

/// Our own point type to the map package one, so only the map code knows that package.
extension GeoPointToLatLng on GeoPoint2 {
  LatLng get latLng => LatLng(lat, lng);
}

/// And back (the donor taps the map to place the pin).
extension LatLngToGeoPoint on LatLng {
  GeoPoint2 get geo => GeoPoint2(latitude, longitude);
}

/// The map tiles layer.
TileLayer osmTileLayer() =>
    TileLayer(urlTemplate: osmTileUrl, userAgentPackageName: 'com.foodrescue.food_rescue', maxNativeZoom: 19);

/// The required "© OpenStreetMap contributors" label (tap opens the license page).
class OsmAttribution extends StatelessWidget {
  const OsmAttribution({super.key});

  @override
  Widget build(BuildContext context) {
    return SimpleAttributionLayer.singleLink(
      backgroundColor: const Color(0xCCFFFFFF),
      foregroundColor: AppColors.ink,
      alignment: AlignmentDirectional.bottomEnd.resolve(Directionality.of(context)),
      text: '© ${context.l10n.mapAttribution}',
      onTap: () =>
          launchUrl(Uri.parse('https://www.openstreetmap.org/copyright'), mode: LaunchMode.externalApplication),
    );
  }
}

/// The brand pin used for a donation or a chosen location.
class MapPin extends StatelessWidget {
  const MapPin({super.key, this.color = AppColors.primary, this.icon = Icons.location_on, this.size = 44});

  final Color color;
  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Icon(
      icon,
      size: size,
      color: color,
      shadows: const [Shadow(color: Color(0x55000000), blurRadius: 6, offset: Offset(0, 2))],
    );
  }
}

/// A Marker whose pin tip (bottom centre) sits on the point.
Marker pinMarker(GeoPoint2 point, {Widget child = const MapPin(), double size = 44, Key? key}) =>
    Marker(key: key, point: point.latLng, width: size, height: size, alignment: Alignment.topCenter, child: child);

/// "You are here": a blue dot.
Marker meMarker(GeoPoint2 point, String label) => Marker(
  point: point.latLng,
  width: 22,
  height: 22,
  child: Semantics(
    label: label,
    child: Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E88E5),
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.white, width: 3),
        boxShadow: const [BoxShadow(color: Color(0x55000000), blurRadius: 4)],
      ),
    ),
  ),
);
