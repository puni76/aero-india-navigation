import '../../../core/utils/json_utils.dart';
import 'enums.dart';
import 'map_point.dart';

class Beacon {
  const Beacon({
    required this.id,
    required this.floorId,
    required this.uuid,
    required this.major,
    required this.minor,
    required this.position,
    this.txPower = -59,
    this.installationLocation = '',
    this.calibrationNote = '',
    this.isActive = true,
  });

  factory Beacon.fromJson(Map<String, dynamic> json) => Beacon(
    id: json['id'] as String,
    floorId: json['floorId'] as String,
    uuid: (json['uuid'] as String).toUpperCase(),
    major: toInt(json['major']),
    minor: toInt(json['minor']),
    position: MapPoint.fromJson(asJsonMap(json['position'])),
    txPower: toInt(json['txPower'], -59),
    installationLocation: json['installationLocation'] as String? ?? '',
    calibrationNote: json['calibrationNote'] as String? ?? '',
    isActive: toBool(json['isActive'], true),
  );

  final String id;
  final String floorId;
  final String uuid;
  final int major;
  final int minor;
  final MapPoint position;

  /// Measured RSSI at 1 metre, in dBm.
  final int txPower;
  final String installationLocation;
  final String calibrationNote;
  final bool isActive;

  String get identityKey => beaconKey(uuid, major, minor);

  static String beaconKey(String uuid, int major, int minor) =>
      '${uuid.toUpperCase()}:$major:$minor';

  Beacon copyWith({
    MapPoint? position,
    String? uuid,
    int? major,
    int? minor,
    int? txPower,
    String? installationLocation,
    String? calibrationNote,
    bool? isActive,
  }) => Beacon(
    id: id,
    floorId: floorId,
    uuid: uuid ?? this.uuid,
    major: major ?? this.major,
    minor: minor ?? this.minor,
    position: position ?? this.position,
    txPower: txPower ?? this.txPower,
    installationLocation: installationLocation ?? this.installationLocation,
    calibrationNote: calibrationNote ?? this.calibrationNote,
    isActive: isActive ?? this.isActive,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'floorId': floorId,
    'uuid': uuid,
    'major': major,
    'minor': minor,
    'position': position.toJson(),
    'txPower': txPower,
    'installationLocation': installationLocation,
    'calibrationNote': calibrationNote,
    'isActive': isActive,
  };
}

class QrCheckpoint {
  const QrCheckpoint({
    required this.id,
    required this.floorId,
    required this.nodeId,
    required this.position,
    this.label = '',
    this.isActive = true,
  });

  factory QrCheckpoint.fromJson(Map<String, dynamic> json) => QrCheckpoint(
    id: json['id'] as String,
    floorId: json['floorId'] as String,
    nodeId: json['nodeId'] as String,
    position: MapPoint.fromJson(asJsonMap(json['position'])),
    label: json['label'] as String? ?? '',
    isActive: toBool(json['isActive'], true),
  );

  final String id;
  final String floorId;
  final String nodeId;
  final MapPoint position;
  final String label;
  final bool isActive;

  QrCheckpoint copyWith({MapPoint? position, String? nodeId, String? label, bool? isActive}) =>
      QrCheckpoint(
        id: id,
        floorId: floorId,
        nodeId: nodeId ?? this.nodeId,
        position: position ?? this.position,
        label: label ?? this.label,
        isActive: isActive ?? this.isActive,
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'floorId': floorId,
    'nodeId': nodeId,
    'position': position.toJson(),
    'label': label,
    'isActive': isActive,
  };
}

/// One position estimate from a location provider.
class LocationFix {
  const LocationFix({
    required this.position,
    required this.floorId,
    required this.source,
    required this.confidence,
    required this.accuracyMetres,
    required this.timestamp,
    this.isSimulated = false,
    this.nodeId,
  });

  final MapPoint position;
  final String floorId;
  final LocationSource source;

  /// 0..1 estimate of how trustworthy this fix is.
  final double confidence;
  final double accuracyMetres;
  final DateTime timestamp;

  /// True for demo/simulator fixes; these must never be presented as live.
  final bool isSimulated;

  /// Set when the fix is pinned to a known node (QR checkpoint, manual pick).
  final String? nodeId;

  Duration age(DateTime now) => now.difference(timestamp);

  LocationFix copyWith({double? confidence, LocationSource? source}) => LocationFix(
    position: position,
    floorId: floorId,
    source: source ?? this.source,
    confidence: confidence ?? this.confidence,
    accuracyMetres: accuracyMetres,
    timestamp: timestamp,
    isSimulated: isSimulated,
    nodeId: nodeId,
  );
}
