import 'dart:math' as math;

/// A point on Earth in degrees. Kept free of any map or Firebase package, so
/// the math below can be unit-tested on its own.
class GeoPoint2 {
  const GeoPoint2(this.lat, this.lng);

  final double lat;
  final double lng;

  @override
  bool operator ==(Object other) => other is GeoPoint2 && other.lat == lat && other.lng == lng;

  @override
  int get hashCode => Object.hash(lat, lng);

  @override
  String toString() => 'GeoPoint2($lat, $lng)';
}

/// Cairo city centre: where maps start when we don't know the person's location.
const cairo = GeoPoint2(30.0444, 31.2357);

/// Straight-line ("as the crow flies") distance in kilometres.
/// Same formula and Earth radius as the website's lib/geo.ts.
double distanceKm(GeoPoint2 a, GeoPoint2 b) {
  const earthRadiusKm = 6371.0;
  double rad(double deg) => deg * math.pi / 180;

  final dLat = rad(b.lat - a.lat);
  final dLng = rad(b.lng - a.lng);
  final h =
      math.pow(math.sin(dLat / 2), 2) + math.cos(rad(a.lat)) * math.cos(rad(b.lat)) * math.pow(math.sin(dLng / 2), 2);
  return 2 * earthRadiusKm * math.asin(math.min(1, math.sqrt(h)));
}

const _base32 = '0123456789bcdefghjkmnpqrstuvwxyz';

/// Standard geohash of a point. Precision 9 is a box of about 5 m x 5 m.
///
/// Every donation saves one now, so we can switch to geohash range queries
/// later without changing any data (docs/data-model.md, section 7).
String encodeGeohash(GeoPoint2 p, {int precision = 9}) {
  var latMin = -90.0, latMax = 90.0, lngMin = -180.0, lngMax = 180.0;
  final out = StringBuffer();
  var bit = 0, ch = 0;
  var evenBit = true; // geohash starts with longitude

  while (out.length < precision) {
    if (evenBit) {
      final mid = (lngMin + lngMax) / 2;
      if (p.lng >= mid) {
        ch = (ch << 1) | 1;
        lngMin = mid;
      } else {
        ch = ch << 1;
        lngMax = mid;
      }
    } else {
      final mid = (latMin + latMax) / 2;
      if (p.lat >= mid) {
        ch = (ch << 1) | 1;
        latMin = mid;
      } else {
        ch = ch << 1;
        latMax = mid;
      }
    }
    evenBit = !evenBit;
    if (++bit == 5) {
      out.write(_base32[ch]);
      bit = 0;
      ch = 0;
    }
  }
  return out.toString();
}

/// The middle of a geohash cell (null for an invalid geohash). Used for the Impact map's
/// area cells.
GeoPoint2? decodeGeohashCenter(String hash) {
  if (hash.isEmpty) return null;
  var latMin = -90.0, latMax = 90.0, lngMin = -180.0, lngMax = 180.0;
  var evenBit = true;
  for (final c in hash.split('')) {
    final value = _base32.indexOf(c);
    if (value < 0) return null;
    for (var bit = 4; bit >= 0; bit--) {
      final on = (value >> bit) & 1 == 1;
      if (evenBit) {
        final mid = (lngMin + lngMax) / 2;
        on ? lngMin = mid : lngMax = mid;
      } else {
        final mid = (latMin + latMax) / 2;
        on ? latMin = mid : latMax = mid;
      }
      evenBit = !evenBit;
    }
  }
  return GeoPoint2((latMin + latMax) / 2, (lngMin + lngMax) / 2);
}
