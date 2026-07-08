import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import '../core/services/bluetooth_service.dart';
import '../core/services/permission_service.dart';
import '../core/services/notification_service.dart';
import '../core/services/location_service.dart';
import '../core/services/storage_service.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final BluetoothTrackerService bluetoothService =
      BluetoothTrackerService();

  final PermissionService permissionService =
      PermissionService();

  final LocationService locationService =
      LocationService();

  final StorageService storageService =
      StorageService();

  List<ScanResult> devices = [];
  ScanResult? trackedDevice;

  int? trackedRssi;
  bool deviceConnected = false;

  int missedScans = 0;

  bool notificationSent = false;

  @override
  void initState() {
    super.initState();

    permissionService.requestPermissions();

    bluetoothService.scanResults.listen((results) async {
      print("Found ${results.length} devices");

      for (final r in results) {
        print(
          "Name: ${r.device.platformName}, "
          "ID: ${r.device.remoteId.str}, "
          "RSSI: ${r.rssi}",
        );
      }

      setState(() {
        devices = results;
      });

      if (trackedDevice != null) {
        final match = results.where(
          (r) =>
              r.device.remoteId ==
              trackedDevice!.device.remoteId,
        );

        if (match.isNotEmpty) {
          setState(() {
            trackedRssi = match.first.rssi;
            deviceConnected = true;
            missedScans = 0;
            notificationSent = false;
          });
        } else {
          missedScans++;

          if (missedScans >= 3) {
            setState(() {
              trackedRssi = null;
              deviceConnected = false;
            });

            if (!notificationSent) {
              final position =
                  await locationService.getCurrentLocation();

              if (position != null) {
                await storageService.saveLocation(
                  deviceName:
                      trackedDevice!.device.platformName.isNotEmpty
                          ? trackedDevice!
                              .device.platformName
                          : trackedDevice!
                              .device.remoteId
                              .str,
                  latitude: position.latitude,
                  longitude: position.longitude,
                  timestamp: DateTime.now(),
                );
                await storageService.printSavedLocation();
                print(
                  "Location Saved: "
                  "${position.latitude}, "
                  "${position.longitude}",
                );
              }

              await NotificationService
                  .showLostDeviceNotification(
                trackedDevice!.device.platformName.isNotEmpty
                    ? trackedDevice!.device.platformName
                    : trackedDevice!.device.remoteId.str,
              );

              notificationSent = true;
            }
          }
        }
      }
    });
  }

  Future<void> scanDevices() async {
    await bluetoothService.startScan();
  }

  void trackDevice(ScanResult device) {
    setState(() {
      trackedDevice = device;
      trackedRssi = device.rssi;
      deviceConnected = true;

      missedScans = 0;
      notificationSent = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          "Now tracking: ${device.device.platformName.isNotEmpty ? device.device.platformName : device.device.remoteId.str}",
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
     appBar: AppBar(
     title: const Text("Bluetooth Tracker"),
     actions: [
      IconButton(
       icon: const Icon(Icons.settings),
       onPressed: () {
         Navigator.push(
           context,
           MaterialPageRoute(
             builder: (_) =>
                 const SettingsScreen(),
           ),
          );
           },
       ),
            ],
        ),
      floatingActionButton: FloatingActionButton(
        onPressed: scanDevices,
        child: const Icon(Icons.bluetooth_searching),
      ),
      body: Column(
        children: [
          if (trackedDevice != null)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.all(10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.shade100,
                borderRadius:
                    BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Currently Tracking",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    trackedDevice!
                            .device
                            .platformName
                            .isNotEmpty
                        ? trackedDevice!
                            .device
                            .platformName
                        : trackedDevice!
                            .device
                            .remoteId
                            .str,
                  ),

                  const SizedBox(height: 8),

                  Text(
                    deviceConnected
                        ? "🟢 Connected"
                        : "🔴 Device Lost",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    trackedRssi != null
                        ? "RSSI: $trackedRssi dBm"
                        : "RSSI: --",
                  ),

                  const SizedBox(height: 5),

                  Text(
                    "Missed Scans: $missedScans",
                    style: const TextStyle(
                      color: Colors.red,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

          Expanded(
            child: ListView.builder(
              itemCount: devices.length,
              itemBuilder:
                  (context, index) {
                final result = devices[index];

                return Card(
                  margin:
                      const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  child: ListTile(
                    leading: const Icon(
                      Icons.bluetooth,
                      color: Colors.blue,
                    ),
                    title: Text(
                      result.device.platformName
                              .isNotEmpty
                          ? result
                              .device.platformName
                          : result
                              .device.remoteId.str,
                    ),
                    subtitle: Text(
                      "RSSI: ${result.rssi} dBm\n"
                      "ID: ${result.device.remoteId.str}",
                    ),
                    trailing: ElevatedButton(
                      onPressed: () =>
                          trackDevice(result),
                      child:
                          const Text("Track"),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}