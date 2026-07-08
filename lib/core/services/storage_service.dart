import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  // ==========================
  // Last Known Location
  // ==========================

  Future<void> saveLocation({
    required String deviceName,
    required double latitude,
    required double longitude,
    required DateTime timestamp,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString("deviceName", deviceName);
    await prefs.setDouble("latitude", latitude);
    await prefs.setDouble("longitude", longitude);
    await prefs.setString(
      "timestamp",
      timestamp.toIso8601String(),
    );
  }

  // ==========================
  // Print Saved Location
  // ==========================

  Future<void> printSavedLocation() async {
    final prefs = await SharedPreferences.getInstance();

    print("=================================");
    print("LAST SAVED LOCATION");
    print("=================================");
    print("Device Name : ${prefs.getString("deviceName")}");
    print("Latitude    : ${prefs.getDouble("latitude")}");
    print("Longitude   : ${prefs.getDouble("longitude")}");
    print("Timestamp   : ${prefs.getString("timestamp")}");
    print("=================================");
  }

  // ==========================
  // Read Saved Location
  // ==========================

  Future<Map<String, dynamic>> getSavedLocation() async {
    final prefs = await SharedPreferences.getInstance();

    return {
      "deviceName": prefs.getString("deviceName"),
      "latitude": prefs.getDouble("latitude"),
      "longitude": prefs.getDouble("longitude"),
      "timestamp": prefs.getString("timestamp"),
    };
  }

  // ==========================
  // Alert Distance
  // ==========================

  Future<void> saveAlertDistance(double distance) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble("alertDistance", distance);
  }

  Future<double> getAlertDistance() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble("alertDistance") ?? 50.0;
  }

  // ==========================
  // Notifications
  // ==========================

  Future<void> saveNotificationsEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool("notificationsEnabled", enabled);
  }

  Future<bool> getNotificationsEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool("notificationsEnabled") ?? true;
  }

  // ==========================
  // Auto Reconnect
  // ==========================

  Future<void> saveAutoReconnect(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool("autoReconnect", enabled);
  }

  Future<bool> getAutoReconnect() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool("autoReconnect") ?? true;
  }

  // ==========================
  // Scan Interval
  // ==========================

  Future<void> saveScanInterval(int seconds) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt("scanInterval", seconds);
  }

  Future<int> getScanInterval() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt("scanInterval") ?? 5;
  }
}