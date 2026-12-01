import 'entity.dart';
class Warehouse extends Entity {
  final String _code;
  String _location;
  int _capacity;

  Warehouse(super.id, super.name, String code, String location, int capacity)
      : _code = checkCode(code),
        _location = checkLocation(location),
        _capacity = checkCapacity(capacity);

  static String checkCode(String warehouseCode) {
    if (!RegExp(r'^[A-Z]{3}\d{3}$').hasMatch(warehouseCode.trim())) {
      throw ArgumentError('Code must be 3 capital letters then 3 digits (e.g. CAI001).');
    }
    return warehouseCode.trim();
  }
  static String checkLocation(String warehouseLocation) {
    if (warehouseLocation.trim().isEmpty) {
      throw ArgumentError('Capacity must be positive.');
    }
    return warehouseLocation;
  }
  static int checkCapacity(int warehouseCapacity) {
    if (warehouseCapacity <= 0) {
      throw ArgumentError('Capacity must be positive.');
    }
    return warehouseCapacity;
  }

  String get code => _code;
  String get location => _location;
  set location(String v) => _location = checkLocation(location);
  int get capacity => _capacity;
  set capacity(int capacity) => _capacity = checkCapacity(capacity);

  @override
  String describe() =>
      'Warehouse #$id | $name | code: $_code | $_location | capacity: $_capacity';
}