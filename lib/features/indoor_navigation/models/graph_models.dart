import '../../../core/utils/json_utils.dart';
import 'enums.dart';
import 'map_point.dart';

class NavNode {
  const NavNode({
    required this.id,
    required this.floorId,
    required this.position,
    this.type = NodeType.corridor,
    this.name = '',
  });

  factory NavNode.fromJson(Map<String, dynamic> json) => NavNode(
    id: json['id'] as String,
    floorId: json['floorId'] as String,
    position: MapPoint.fromJson(asJsonMap(json['position'])),
    type: enumFromName(NodeType.values, json['type'], NodeType.corridor),
    name: json['name'] as String? ?? '',
  );

  final String id;
  final String floorId;
  final MapPoint position;
  final NodeType type;
  final String name;

  NavNode copyWith({MapPoint? position, NodeType? type, String? name}) => NavNode(
    id: id,
    floorId: floorId,
    position: position ?? this.position,
    type: type ?? this.type,
    name: name ?? this.name,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'floorId': floorId,
    'position': position.toJson(),
    'type': type.name,
    'name': name,
  };
}

/// A walkable connection between two nodes on the same floor.
class NavEdge {
  const NavEdge({
    required this.id,
    required this.fromNodeId,
    required this.toNodeId,
    this.waypoints = const [],
    this.distanceOverrideMetres,
    this.direction = EdgeDirection.bidirectional,
    this.isAccessible = true,
    this.emergencyApproved = true,
    this.isRestricted = false,
    this.isActive = true,
  });

  factory NavEdge.fromJson(Map<String, dynamic> json) => NavEdge(
    id: json['id'] as String,
    fromNodeId: json['fromNodeId'] as String,
    toNodeId: json['toNodeId'] as String,
    waypoints: listFromJson(json['waypoints'], MapPoint.fromJson),
    distanceOverrideMetres: toDoubleOrNull(json['distanceOverrideMetres']),
    direction: enumFromName(EdgeDirection.values, json['direction'], EdgeDirection.bidirectional),
    isAccessible: toBool(json['isAccessible'], true),
    emergencyApproved: toBool(json['emergencyApproved'], true),
    isRestricted: toBool(json['isRestricted']),
    isActive: toBool(json['isActive'], true),
  );

  final String id;
  final String fromNodeId;
  final String toNodeId;

  /// Intermediate corridor points between the two nodes, in order from
  /// [fromNodeId] to [toNodeId]. Lets the drawn route follow curved passages.
  final List<MapPoint> waypoints;

  /// When null, distance is computed from the geometry and floor scale.
  final double? distanceOverrideMetres;
  final EdgeDirection direction;
  final bool isAccessible;
  final bool emergencyApproved;
  final bool isRestricted;
  final bool isActive;

  /// Full polyline including the node endpoints.
  List<MapPoint> geometry(MapPoint from, MapPoint to) => [from, ...waypoints, to];

  NavEdge copyWith({
    List<MapPoint>? waypoints,
    double? distanceOverrideMetres,
    bool clearDistanceOverride = false,
    EdgeDirection? direction,
    bool? isAccessible,
    bool? emergencyApproved,
    bool? isRestricted,
    bool? isActive,
  }) => NavEdge(
    id: id,
    fromNodeId: fromNodeId,
    toNodeId: toNodeId,
    waypoints: waypoints ?? this.waypoints,
    distanceOverrideMetres: clearDistanceOverride
        ? null
        : distanceOverrideMetres ?? this.distanceOverrideMetres,
    direction: direction ?? this.direction,
    isAccessible: isAccessible ?? this.isAccessible,
    emergencyApproved: emergencyApproved ?? this.emergencyApproved,
    isRestricted: isRestricted ?? this.isRestricted,
    isActive: isActive ?? this.isActive,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'fromNodeId': fromNodeId,
    'toNodeId': toNodeId,
    'waypoints': waypoints.map((e) => e.toJson()).toList(),
    'distanceOverrideMetres': distanceOverrideMetres,
    'direction': direction.name,
    'isAccessible': isAccessible,
    'emergencyApproved': emergencyApproved,
    'isRestricted': isRestricted,
    'isActive': isActive,
  };
}

/// A vertical transition (elevator, stairs, ...) between nodes on two floors.
class FloorConnection {
  const FloorConnection({
    required this.id,
    required this.fromNodeId,
    required this.toNodeId,
    required this.type,
    double? costSeconds,
    bool? isAccessible,
    this.bidirectional = true,
    this.emergencyApproved = true,
    this.isActive = true,
  }) : costSeconds = costSeconds ?? type.defaultCostSeconds,
       isAccessible = isAccessible ?? type.defaultAccessible;

  factory FloorConnection.fromJson(Map<String, dynamic> json) {
    final type = enumFromName(FloorConnectionType.values, json['type'], FloorConnectionType.other);
    return FloorConnection(
      id: json['id'] as String,
      fromNodeId: json['fromNodeId'] as String,
      toNodeId: json['toNodeId'] as String,
      type: type,
      costSeconds: toDoubleOrNull(json['costSeconds']),
      isAccessible: json['isAccessible'] == null ? null : toBool(json['isAccessible']),
      bidirectional: toBool(json['bidirectional'], true),
      emergencyApproved: toBool(json['emergencyApproved'], true),
      isActive: toBool(json['isActive'], true),
    );
  }

  final String id;
  final String fromNodeId;
  final String toNodeId;
  final FloorConnectionType type;
  final double costSeconds;
  final bool isAccessible;
  final bool bidirectional;
  final bool emergencyApproved;
  final bool isActive;

  Map<String, dynamic> toJson() => {
    'id': id,
    'fromNodeId': fromNodeId,
    'toNodeId': toNodeId,
    'type': type.name,
    'costSeconds': costSeconds,
    'isAccessible': isAccessible,
    'bidirectional': bidirectional,
    'emergencyApproved': emergencyApproved,
    'isActive': isActive,
  };
}

/// A non-walkable polygon (staff area, closure, construction). Normal routing
/// never uses an edge whose geometry crosses an active zone.
class RestrictionZone {
  const RestrictionZone({
    required this.id,
    required this.floorId,
    required this.name,
    required this.polygon,
    this.reason = '',
    this.isActive = true,
  });

  factory RestrictionZone.fromJson(Map<String, dynamic> json) => RestrictionZone(
    id: json['id'] as String,
    floorId: json['floorId'] as String,
    name: json['name'] as String,
    polygon: listFromJson(json['polygon'], MapPoint.fromJson),
    reason: json['reason'] as String? ?? '',
    isActive: toBool(json['isActive'], true),
  );

  final String id;
  final String floorId;
  final String name;
  final List<MapPoint> polygon;
  final String reason;
  final bool isActive;

  RestrictionZone copyWith({List<MapPoint>? polygon, String? name, String? reason, bool? isActive}) =>
      RestrictionZone(
        id: id,
        floorId: floorId,
        name: name ?? this.name,
        polygon: polygon ?? this.polygon,
        reason: reason ?? this.reason,
        isActive: isActive ?? this.isActive,
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'floorId': floorId,
    'name': name,
    'polygon': polygon.map((e) => e.toJson()).toList(),
    'reason': reason,
    'isActive': isActive,
  };
}
