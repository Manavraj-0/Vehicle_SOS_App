import 'dart:async';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'bluetooth_service.dart'; // Import the abstract class

class MockBluetoothService implements AppBluetoothService {
  MockBluetoothService._(); // private constructor
  static final instance = MockBluetoothService._();

  final StreamController<bool> _isScanningController = StreamController<bool>.broadcast();
  final StreamController<List<ScanResult>> _scanResultsController = StreamController<List<ScanResult>>.broadcast();
  final StreamController<BluetoothConnectionState> _connectionStateController = StreamController<BluetoothConnectionState>.broadcast();
  final StreamController<BluetoothDevice?> _connectedDeviceController = StreamController<BluetoothDevice?>.broadcast();
  final StreamController<SystemData> _systemDataController = StreamController<SystemData>.broadcast();

  @override
  Stream<bool> get isScanning => _isScanningController.stream;

  @override
  Stream<List<ScanResult>> get scanResults => _scanResultsController.stream;

  @override
  Stream<BluetoothConnectionState> get connectionState => _connectionStateController.stream;

  @override
  Stream<BluetoothDevice?> get connectedDevice => _connectedDeviceController.stream;

  @override
  Stream<SystemData> get systemData => _systemDataController.stream;

  @override
  Future<void> startScan() async {
    _isScanningController.add(true);
    await Future.delayed(const Duration(seconds: 2));
    
    // Create mock scan results with all required parameters
    _scanResultsController.add([
      ScanResult(
        device: BluetoothDevice(remoteId: const DeviceIdentifier('00:11:22:33:44:55')),
        advertisementData: AdvertisementData(
          advName: 'ESP32-SOS',
          txPowerLevel: -10,
          appearance: 0,
          connectable: true,
          manufacturerData: {},
          serviceData: {},
          serviceUuids: [Guid("12345678-1234-1234-1234-1234567890ab")],
        ),
        rssi: -50,
        timeStamp: DateTime.now(),
      ),
      ScanResult(
        device: BluetoothDevice(remoteId: const DeviceIdentifier('66:77:88:99:AA:BB')),
        advertisementData: AdvertisementData(
          advName: 'Other Device',
          txPowerLevel: -12,
          appearance: 0,
          connectable: true,
          manufacturerData: {},
          serviceData: {},
          serviceUuids: [],
        ),
        rssi: -60,
        timeStamp: DateTime.now(),
      ),
    ]);
    _isScanningController.add(false);
  }

  @override
  Future<void> stopScan() async {
    _isScanningController.add(false);
  }

  @override
  Future<void> connect(BluetoothDevice device) async {
    _connectionStateController.add(BluetoothConnectionState.connected);
    _connectedDeviceController.add(device);
    
    // Start sending mock system data
    _startMockDataStream();
  }

  @override
  Future<void> disconnect() async {
    _connectionStateController.add(BluetoothConnectionState.disconnected);
    _connectedDeviceController.add(null);
  }

  @override
  Future<void> sendData(String data) async {
    // Simulate sending data
    await Future.delayed(const Duration(milliseconds: 100));
  }

  void _startMockDataStream() {
    Timer.periodic(const Duration(seconds: 2), (timer) {
      if (_connectedDeviceController.hasListener) {
        final mockData = SystemData(
          battery: 85 + (DateTime.now().second % 15),
          isEmergency: DateTime.now().second % 30 == 0,
          gpsSignal: true,
          sensorStatus: true,
          alertsCount: DateTime.now().second % 5,
        );
        _systemDataController.add(mockData);
      } else {
        timer.cancel();
      }
    });
  }
}