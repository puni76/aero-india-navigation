enum PoiCategory {
  exhibitionStall('Exhibition Stall'),
  pavilion('Pavilion'),
  conferenceHall('Conference Hall'),
  washroom('Washroom'),
  foodCourt('Food Court'),
  registration('Registration Counter'),
  entrance('Entrance'),
  exit('Exit'),
  parking('Parking'),
  emergencyExit('Emergency Exit'),
  informationDesk('Information Desk'),
  elevator('Elevator'),
  staircase('Staircase'),
  other('Other');

  const PoiCategory(this.label);
  final String label;
}

/// Attendee-facing category shortcuts. Each groups one or more [PoiCategory].
enum PoiFilter {
  all('All', []),
  stalls('Stalls', [PoiCategory.exhibitionStall]),
  pavilions('Pavilions', [PoiCategory.pavilion]),
  conference('Conference', [PoiCategory.conferenceHall]),
  washrooms('Washrooms', [PoiCategory.washroom]),
  food('Food', [PoiCategory.foodCourt]),
  parking('Parking', [PoiCategory.parking]),
  facilities('Facilities', [
    PoiCategory.registration,
    PoiCategory.informationDesk,
    PoiCategory.entrance,
    PoiCategory.exit,
    PoiCategory.emergencyExit,
    PoiCategory.elevator,
    PoiCategory.staircase,
    PoiCategory.other,
  ]);

  const PoiFilter(this.label, this.categories);
  final String label;
  final List<PoiCategory> categories;

  bool matches(PoiCategory category) =>
      this == PoiFilter.all || categories.contains(category);
}

enum NodeType {
  startPoint('Start Point'),
  entrance('Entrance'),
  corridor('Corridor'),
  junction('Junction'),
  destination('Destination'),
  elevator('Elevator'),
  staircase('Staircase'),
  exit('Exit'),
  other('Other');

  const NodeType(this.label);
  final String label;
}

enum EdgeDirection {
  bidirectional('Two-way'),
  forward('One-way (start to end)');

  const EdgeDirection(this.label);
  final String label;
}

enum FloorConnectionType {
  elevator('Elevator', 30, true),
  stairs('Stairs', 20, false),
  escalator('Escalator', 25, false),
  ramp('Ramp', 15, true),
  other('Other', 20, false);

  const FloorConnectionType(
    this.label,
    this.defaultCostSeconds,
    this.defaultAccessible,
  );
  final String label;
  final double defaultCostSeconds;
  final bool defaultAccessible;
}

enum MapAssetFormat { png, jpg, svg }

enum LocationSource {
  qr('QR checkpoint'),
  ble('Bluetooth beacons'),
  gps('GPS'),
  wifiRtt('Wi-Fi RTT'),
  manual('Manually selected'),
  simulated('Simulated (demo)');

  const LocationSource(this.label);
  final String label;
}

enum RouteProfile {
  shortest('Shortest'),
  accessible('Accessible'),
  emergency('Emergency');

  const RouteProfile(this.label);
  final String label;

  /// Walking speed used for ETA estimates, in metres per second.
  double get walkingSpeed => this == RouteProfile.accessible ? 0.8 : 1.2;
}

enum Maneuver {
  start,
  straight,
  slightLeft,
  slightRight,
  left,
  right,
  uTurn,
  elevator,
  stairs,
  escalator,
  ramp,
  arrive,
}
