class DeviceModel {
  final String id;
  final String name;
  final int rssi;
  bool isTracked;

  DeviceModel({
    required this.id,
    required this.name,
    required this.rssi,
    this.isTracked = false,
  });
}