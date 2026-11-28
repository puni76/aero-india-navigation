import 'dart:math' as math;

import '../../../core/utils/json_utils.dart';

/// A position in normalized map space: `x` and `y` are in `0..1` relative to
/// the floor image's intrinsic width and height (`0,0` is the top-left).
class MapPoint {
  const MapPoint(this.x, this.y);

  factory MapPoint.fromJson(Map<String, dynamic> json) =>
      MapPoint(toDouble(json['x']), toDouble(json['y']));

  final double x;
  final double y;

  Map<String, dynamic> toJson() => {'x': x, 'y': y};

  MapPoint clamp() => MapPoint(x.clamp(0.0, 1.0), y.clamp(0.0, 1.0));

  @override
  bool operator ==(Object other) =>
      other is MapPoint && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(x, y);

  @override
  String toString() =>
      'MapPoint(${x.toStringAsFixed(4)}, ${y.toStringAsFixed(4)})';
}

/// Converts normalized points on one floor to metres using the floor image's
/// pixel size and its calibrated metres-per-pixel scale.
class FloorMetrics {
  const FloorMetrics({
    required this.widthPx,
    required this.heightPx,
    required this.metresPerPixel,
  });

  final double widthPx;
  final double heightPx;
  final double metresPerPixel;

  double distanceMetres(MapPoint a, MapPoint b) {
    final dx = (a.x - b.x) * widthPx;
    final dy = (a.y - b.y) * heightPx;
    return math.sqrt(dx * dx + dy * dy) * metresPerPixel;
  }

  double polylineMetres(List<MapPoint> points) {
    var total = 0.0;
    for (var i = 1; i < points.length; i++) {
      total += distanceMetres(points[i - 1], points[i]);
    }
    return total;
  }

  /// Metric offset of [p] from the floor origin, used by trilateration and
  /// geometry code that needs isotropic units.
  ({double x, double y}) toMetres(MapPoint p) =>
      (x: p.x * widthPx * metresPerPixel, y: p.y * heightPx * metresPerPixel);

  MapPoint fromMetres(double mx, double my) =>
      MapPoint(mx / (widthPx * metresPerPixel), my / (heightPx * metresPerPixel));
}

class GeoControlPoint {
  const GeoControlPoint({
    required this.latitude,
    required this.longitude,
    required this.mapPoint,
  });

  factory GeoControlPoint.fromJson(Map<String, dynamic> json) =>
      GeoControlPoint(
        latitude: toDouble(json['latitude']),
        longitude: toDouble(json['longitude']),
        mapPoint: MapPoint.fromJson(asJsonMap(json['mapPoint'])),
      );

  final double latitude;
  final double longitude;
  final MapPoint mapPoint;

  Map<String, dynamic> toJson() => {
    'latitude': latitude,
    'longitude': longitude,
    'mapPoint': mapPoint.toJson(),
  };
}
