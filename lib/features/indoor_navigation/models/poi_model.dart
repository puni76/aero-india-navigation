import '../../../core/utils/json_utils.dart';
import 'enums.dart';
import 'map_point.dart';

class Poi {
  const Poi({
    required this.id,
    required this.floorId,
    required this.name,
    required this.category,
    required this.position,
    this.code = '',
    this.description = '',
    this.nodeId,
    this.isAccessible = true,
    this.isVisible = true,
  });

  factory Poi.fromJson(Map<String, dynamic> json) => Poi(
    id: json['id'] as String,
    floorId: json['floorId'] as String,
    name: json['name'] as String,
    category: enumFromName(PoiCategory.values, json['category'], PoiCategory.other),
    position: MapPoint.fromJson(asJsonMap(json['position'])),
    code: json['code'] as String? ?? '',
    description: json['description'] as String? ?? '',
    nodeId: json['nodeId'] as String?,
    isAccessible: toBool(json['isAccessible'], true),
    isVisible: toBool(json['isVisible'], true),
  );

  final String id;
  final String floorId;
  final String name;
  final PoiCategory category;
  final MapPoint position;
  final String code;
  final String description;

  /// Navigation node that routes to this destination ends at.
  final String? nodeId;
  final bool isAccessible;
  final bool isVisible;

  bool matchesQuery(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return name.toLowerCase().contains(q) ||
        code.toLowerCase().contains(q) ||
        category.label.toLowerCase().contains(q) ||
        description.toLowerCase().contains(q);
  }

  Poi copyWith({
    String? name,
    PoiCategory? category,
    MapPoint? position,
    String? code,
    String? description,
    String? nodeId,
    bool clearNode = false,
    bool? isAccessible,
    bool? isVisible,
  }) => Poi(
    id: id,
    floorId: floorId,
    name: name ?? this.name,
    category: category ?? this.category,
    position: position ?? this.position,
    code: code ?? this.code,
    description: description ?? this.description,
    nodeId: clearNode ? null : nodeId ?? this.nodeId,
    isAccessible: isAccessible ?? this.isAccessible,
    isVisible: isVisible ?? this.isVisible,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'floorId': floorId,
    'name': name,
    'category': category.name,
    'position': position.toJson(),
    'code': code,
    'description': description,
    'nodeId': nodeId,
    'isAccessible': isAccessible,
    'isVisible': isVisible,
  };
}
