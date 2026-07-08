import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class BluetoothTrackerService {
  Stream<List<ScanResult>> get scanResults =>
      FlutterBluePlus.onScanResults;

  Future<void> startScan() async {
    if (await FlutterBluePlus.isSupported == false) {
      throw Exception("Bluetooth not supported");
    }

    if (!await FlutterBluePlus.adapterState
        .first
        .then((state) => state == BluetoothAdapterState.on)) {
      throw Exception("Bluetooth is turned OFF");
    }

    if (FlutterBluePlus.isScanningNow) {
      return;
    }

    await FlutterBluePlus.startScan(
      timeout: const Duration(seconds: 5),
      androidUsesFineLocation: true,
    );
  }

  Future<void> stopScan() async {
    if (FlutterBluePlus.isScanningNow) {
      await FlutterBluePlus.stopScan();
    }
  }

  Stream<BluetoothAdapterState> get bluetoothState =>
      FlutterBluePlus.adapterState;

  Future<bool> isBluetoothOn() async {
    final state = await FlutterBluePlus.adapterState.first;
    return state == BluetoothAdapterState.on;
  }
}