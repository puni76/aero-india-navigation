/// Small helpers shared by the hand-written model `fromJson` factories.
library;

Map<String, dynamic> asJsonMap(Object? value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) {
    return value.map((key, v) => MapEntry(key.toString(), v));
  }
  throw FormatException('Expected a JSON object, got ${value.runtimeType}');
}

List<T> listFromJson<T>(
  Object? value,
  T Function(Map<String, dynamic> json) fromJson,
) {
  if (value == null) return <T>[];
  if (value is! List) {
    throw FormatException('Expected a JSON array, got ${value.runtimeType}');
  }
  return value.map((e) => fromJson(asJsonMap(e))).toList(growable: false);
}

List<String> stringListFromJson(Object? value) {
  if (value == null) return const <String>[];
  if (value is! List) {
    throw FormatException('Expected a JSON array, got ${value.runtimeType}');
  }
  return value.map((e) => e.toString()).toList(growable: false);
}

double toDouble(Object? value, [double fallback = 0]) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? fallback;
  return fallback;
}

double? toDoubleOrNull(Object? value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}

int toInt(Object? value, [int fallback = 0]) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? fallback;
  return fallback;
}

bool toBool(Object? value, [bool fallback = false]) {
  if (value is bool) return value;
  if (value is String) return value == 'true';
  if (value is num) return value != 0;
  return fallback;
}

DateTime toDateTime(Object? value, [DateTime? fallback]) {
  if (value is String) {
    final parsed = DateTime.tryParse(value);
    if (parsed != null) return parsed;
  }
  if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
  return fallback ?? DateTime.fromMillisecondsSinceEpoch(0);
}

DateTime? toDateTimeOrNull(Object? value) {
  if (value == null) return null;
  return toDateTime(value);
}

/// Parses an enum by its `name`, falling back when the value is unknown so
/// that older clients can still read data written by newer ones.
T enumFromName<T extends Enum>(List<T> values, Object? name, T fallback) {
  if (name is String) {
    for (final v in values) {
      if (v.name == name) return v;
    }
  }
  return fallback;
}

bool listEquals<T>(List<T> a, List<T> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
