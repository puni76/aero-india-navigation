import '../../../core/utils/json_utils.dart';
import 'enums.dart';
import 'map_point.dart';

class MapAsset {
  const MapAsset({
    required this.id,
    required this.relativePath,
    required this.format,
    required this.widthPx,
    required this.heightPx,
    this.originalFileName,
  });

  factory MapAsset.fromJson(Map<String, dynamic> json) => MapAsset(
    id: json['id'] as String,
    relativePath: json['relativePath'] as String,
    format: enumFromName(MapAssetFormat.values, json['format'], MapAssetFormat.png),
    widthPx: toDouble(json['widthPx']),
    heightPx: toDouble(json['heightPx']),
    originalFileName: json['originalFileName'] as String?,
  );

  final String id;

  /// Path relative to the AssetStore root, so snapshots survive app-container
  /// path changes between installs.
  final String relativePath;
  final MapAssetFormat format;
  final double widthPx;
  final double heightPx;
  final String? originalFileName;

  double get aspectRatio => heightPx == 0 ? 1 : widthPx / heightPx;

  Map<String, dynamic> toJson() => {
    'id': id,
    'relativePath': relativePath,
    'format': format.name,
    'widthPx': widthPx,
    'heightPx': heightPx,
    'originalFileName': originalFileName,
  };
}

class Building {
  const Building({
    required this.id,
    required this.name,
    this.description = '',
    this.isOutdoor = false,
    this.sortOrder = 0,
    this.isActive = true,
    this.geoControlPoints = const [],
  });

  factory Building.fromJson(Map<String, dynamic> json) => Building(
    id: json['id'] as String,
    name: json['name'] as String,
    description: json['description'] as String? ?? '',
    isOutdoor: toBool(json['isOutdoor']),
    sortOrder: toInt(json['sortOrder']),
    isActive: toBool(json['isActive'], true),
    geoControlPoints: listFromJson(json['geoControlPoints'], GeoControlPoint.fromJson),
  );

  final String id;
  final String name;
  final String description;

  /// Outdoor areas (e.g. the exhibition grounds) are positioned with GPS.
  final bool isOutdoor;
  final int sortOrder;
  final bool isActive;

  /// Lat/lng to map-point pairs used to georeference GPS fixes. Needs 3+.
  final List<GeoControlPoint> geoControlPoints;

  Building copyWith({
    String? name,
    String? description,
    bool? isOutdoor,
    int? sortOrder,
    bool? isActive,
    List<GeoControlPoint>? geoControlPoints,
  }) => Building(
    id: id,
    name: name ?? this.name,
    description: description ?? this.description,
    isOutdoor: isOutdoor ?? this.isOutdoor,
    sortOrder: sortOrder ?? this.sortOrder,
    isActive: isActive ?? this.isActive,
    geoControlPoints: geoControlPoints ?? this.geoControlPoints,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'isOutdoor': isOutdoor,
    'sortOrder': sortOrder,
    'isActive': isActive,
    'geoControlPoints': geoControlPoints.map((e) => e.toJson()).toList(),
  };
}

class VenueFloor {
  const VenueFloor({
    required this.id,
    required this.buildingId,
    required this.name,
    this.level = 0,
    this.isActive = true,
    this.asset,
    this.metresPerPixel = 0.1,
    this.pathLossExponent = 2.0,
  });

  factory VenueFloor.fromJson(Map<String, dynamic> json) => VenueFloor(
    id: json['id'] as String,
    buildingId: json['buildingId'] as String,
    name: json['name'] as String,
    level: toInt(json['level']),
    isActive: toBool(json['isActive'], true),
    asset: json['asset'] == null ? null : MapAsset.fromJson(asJsonMap(json['asset'])),
    metresPerPixel: toDouble(json['metresPerPixel'], 0.1),
    pathLossExponent: toDouble(json['pathLossExponent'], 2.0),
  );

  final String id;
  final String buildingId;
  final String name;

  /// Vertical order within the building; also used for floor sorting.
  final int level;
  final bool isActive;
  final MapAsset? asset;

  /// Calibrated by drawing a reference line of known length on the plan.
  final double metresPerPixel;

  /// Log-distance path-loss exponent used by BLE ranging on this floor.
  final double pathLossExponent;

  FloorMetrics get metrics => FloorMetrics(
    widthPx: asset?.widthPx ?? 1000,
    heightPx: asset?.heightPx ?? 1000,
    metresPerPixel: metresPerPixel,
  );

  VenueFloor copyWith({
    String? name,
    int? level,
    bool? isActive,
    MapAsset? asset,
    double? metresPerPixel,
    double? pathLossExponent,
  }) => VenueFloor(
    id: id,
    buildingId: buildingId,
    name: name ?? this.name,
    level: level ?? this.level,
    isActive: isActive ?? this.isActive,
    asset: asset ?? this.asset,
    metresPerPixel: metresPerPixel ?? this.metresPerPixel,
    pathLossExponent: pathLossExponent ?? this.pathLossExponent,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'buildingId': buildingId,
    'name': name,
    'level': level,
    'isActive': isActive,
    'asset': asset?.toJson(),
    'metresPerPixel': metresPerPixel,
    'pathLossExponent': pathLossExponent,
  };
}
