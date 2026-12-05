import 'dart:math' as math;

class LatLngPoint {
  const LatLngPoint(this.lat, this.lng);
  final double lat;
  final double lng;

  Map<String, dynamic> toJson() => {'lat': lat, 'lng': lng};
  factory LatLngPoint.fromJson(Map<String, dynamic> j) =>
      LatLngPoint((j['lat'] as num).toDouble(), (j['lng'] as num).toDouble());
}

/// Geometry helpers used by the mock routing engine. The real backend uses
/// pedestrian routing (PRD §5.1); the mock approximates it with a detour
/// factor over straight-line distance.
class Geo {
  Geo._();

  /// 5 km/h walking pace (PRD §6.2): ~83 m per minute.
  static const double walkMetersPerMinute = 83.3;

  /// Typical Lagos urban driving including traffic.
  static const double driveMetersPerMinute = 330;

  /// Real walking routes are longer than straight lines.
  static const double routeDetourFactor = 1.3;

  static double haversineMeters(LatLngPoint a, LatLngPoint b) {
    const r = 6371000.0;
    final dLat = _rad(b.lat - a.lat);
    final dLng = _rad(b.lng - a.lng);
    final h = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_rad(a.lat)) * math.cos(_rad(b.lat)) * math.sin(dLng / 2) * math.sin(dLng / 2);
    return 2 * r * math.asin(math.sqrt(h));
  }

  static double _rad(double d) => d * math.pi / 180;

  static int walkMinutes(double straightMeters) =>
      math.max(1, (straightMeters * routeDetourFactor / walkMetersPerMinute).round());

  static int driveMinutes(double straightMeters) =>
      math.max(2, (straightMeters * routeDetourFactor / driveMetersPerMinute).round() + 2);
}
