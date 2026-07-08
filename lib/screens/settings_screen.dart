import 'package:flutter/material.dart';

import '../core/services/storage_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() =>
      _SettingsScreenState();
}

class _SettingsScreenState
    extends State<SettingsScreen> {
  final StorageService storageService =
      StorageService();

  double alertDistance = 50;

  bool notificationsEnabled = true;

  bool autoReconnect = true;

  int scanInterval = 5;

  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadSettings();
  }

  Future<void> loadSettings() async {
    alertDistance =
        await storageService.getAlertDistance();

    notificationsEnabled =
        await storageService
            .getNotificationsEnabled();

    autoReconnect =
        await storageService
            .getAutoReconnect();

    scanInterval =
        await storageService.getScanInterval();

    setState(() {
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(
          child:
              CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Settings"),
      ),
      body: ListView(
        padding:
            const EdgeInsets.all(16),
        children: [

          const Text(
            "Alert Distance",
            style: TextStyle(
              fontWeight:
                  FontWeight.bold,
              fontSize: 18,
            ),
          ),

          Slider(
            min: 10,
            max: 100,
            divisions: 18,
            label:
                "${alertDistance.round()} m",
            value: alertDistance,
            onChanged: (value) async {
              setState(() {
                alertDistance = value;
              });

              await storageService
                  .saveAlertDistance(
                value,
              );
            },
          ),

          Text(
            "${alertDistance.round()} meters",
          ),

          const Divider(height: 35),

          SwitchListTile(
            title: const Text(
              "Enable Notifications",
            ),
            value:
                notificationsEnabled,
            onChanged: (value) async {
              setState(() {
                notificationsEnabled =
                    value;
              });

              await storageService
                  .saveNotificationsEnabled(
                value,
              );
            },
          ),

          SwitchListTile(
            title: const Text(
              "Auto Reconnect",
            ),
            value: autoReconnect,
            onChanged: (value) async {
              setState(() {
                autoReconnect =
                    value;
              });

              await storageService
                  .saveAutoReconnect(
                value,
              );
            },
          ),

          const Divider(height: 35),

          const Text(
            "Scan Interval",
            style: TextStyle(
              fontWeight:
                  FontWeight.bold,
              fontSize: 18,
            ),
          ),

          const SizedBox(height: 10),

          DropdownButtonFormField<int>(
            value: scanInterval,
            decoration:
                const InputDecoration(
              border:
                  OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(
                value: 2,
                child: Text(
                    "2 Seconds"),
              ),
              DropdownMenuItem(
                value: 5,
                child: Text(
                    "5 Seconds"),
              ),
              DropdownMenuItem(
                value: 10,
                child: Text(
                    "10 Seconds"),
              ),
              DropdownMenuItem(
                value: 15,
                child: Text(
                    "15 Seconds"),
              ),
            ],
            onChanged: (value) async {
              if (value == null) return;

              setState(() {
                scanInterval =
                    value;
              });

              await storageService
                  .saveScanInterval(
                value,
              );
            },
          ),

          const SizedBox(height: 40),

          ElevatedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(
                      context)
                  .showSnackBar(
                const SnackBar(
                  content: Text(
                    "Settings Saved",
                  ),
                ),
              );
            },
            icon:
                const Icon(Icons.save),
            label:
                const Text("Save"),
          ),
        ],
      ),
    );
  }
}