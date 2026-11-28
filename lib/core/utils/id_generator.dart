import 'package:uuid/uuid.dart';

class IdGenerator {
  IdGenerator._();

  static const Uuid _uuid = Uuid();

  /// Random v4 id, optionally prefixed (e.g. `poi_...`) for readability in
  /// exported JSON.
  static String next([String? prefix]) {
    final id = _uuid.v4();
    return prefix == null ? id : '${prefix}_$id';
  }
}
