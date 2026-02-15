import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_reactive_ble/flutter_reactive_ble.dart';
import 'package:permission_handler/permission_handler.dart';

import '../models/ble_device.dart';

/// Basic BLE scanning service (prototype-friendly for Android/iOS).
///
/// Notes:
/// - Scanning requires runtime permissions. On Android 12+ you need
///   BLUETOOTH_SCAN/CONNECT; on older Android versions Location is required.
/// - On iOS, CoreBluetooth prompts the user automatically, but the
///   permission_handler `Permission.bluetooth` is still useful.
/// - Web is not supported by flutter_reactive_ble for scanning.
class BleService {
  // Singleton
  BleService._();
  static final BleService instance = BleService._();

  final FlutterReactiveBle _ble = FlutterReactiveBle();

  StreamSubscription<DiscoveredDevice>? _scanSub;
  final StreamController<BleDevice> _deviceController =
      StreamController<BleDevice>.broadcast();

  /// Stream of discovered devices (optional convenience for UI)
  Stream<BleDevice> get deviceStream => _deviceController.stream;

  /// Whether a scan session is currently active
  bool get isScanning => _scanSub != null;

  /// Start scanning. Calls [onDevice] for each newly discovered device.
  /// Uses a simple de-duplication by device id for this session.
  Future<void> startScan({
    required void Function(BleDevice device) onDevice,
    int minRssi = -100,
  }) async {
    if (kIsWeb) {
      // Not supported on web by this plugin
      return;
    }
    if (isScanning) return; // already scanning

    final permitted = await _ensureBlePermissions();
    if (!permitted) {
      // Consider surfacing a user hint/snackbar from the caller
      return;
    }

    final seen = <String>{};

    // Only discover devices advertising our chat service to ensure they run
    // the same app/protocol and can communicate offline via BLE.
    _scanSub = _ble
        // Scan for all advertising devices to maximize discovery
        .scanForDevices(withServices: const [])
        .listen(
      (device) {
        // Keep the prototype simple: emit first-seen devices only
        if (device.rssi >= minRssi && seen.add(device.id)) {
          final model = BleDevice.fromDiscoveredDevice(device);
          // Callback for immediate handling
          onDevice(model);
          // Also broadcast for listeners
          _deviceController.add(model);
        }
      },
      onError: (e, st) {
        // TODO: surface scan errors to the app's error reporter if needed
      },
      cancelOnError: false,
    );
  }

  /// Stop an active scan.
  Future<void> stopScan() async {
    await _scanSub?.cancel();
    _scanSub = null;
  }

  // --- Simple connection management (single active connection prototype) ---
  StreamSubscription<ConnectionStateUpdate>? _connSub;
  String? _connectedDeviceId;

  bool get isConnected => _connectedDeviceId != null;
  String? get connectedDeviceId => _connectedDeviceId;

  /// Connect to a device and emit connection state updates.
  /// If there's an existing connection, it will be closed first.
  Stream<ConnectionStateUpdate> connect(String deviceId) {
    // Close any existing connection first
    _connSub?.cancel();
    _connSub = null;
    _connectedDeviceId = null;

    final stream = _ble.connectToDevice(id: deviceId, connectionTimeout: const Duration(seconds: 10));

    // Track connection state
    _connSub = stream.listen((update) {
      if (update.connectionState == DeviceConnectionState.connected) {
        _connectedDeviceId = deviceId;
      }
      if (update.connectionState == DeviceConnectionState.disconnected) {
        if (_connectedDeviceId == deviceId) {
          _connectedDeviceId = null;
        }
      }
    });

    return stream;
  }

  /// Disconnect from the current device (if any).
  Future<void> disconnect([String? deviceId]) async {
    await _connSub?.cancel();
    _connSub = null;
    // Note: flutter_reactive_ble disconnects when subscription is cancelled
    if (deviceId == null || _connectedDeviceId == deviceId) {
      _connectedDeviceId = null;
    }
  }

  // --- Nordic UART Service (NUS) helpers for simple text chat ---
  // Many dev boards expose NUS. For phone-to-phone you'd need peripheral mode
  // on one phone exposing this service, which this app does not implement.
  static final Uuid nusService = Uuid.parse('6E400001-B5A3-F393-E0A9-E50E24DCCA9E');
  static final Uuid nusTxChar = Uuid.parse('6E400002-B5A3-F393-E0A9-E50E24DCCA9E'); // write
  static final Uuid nusRxChar = Uuid.parse('6E400003-B5A3-F393-E0A9-E50E24DCCA9E'); // notify

  /// Subscribe to incoming bytes from the NUS RX characteristic.
  Stream<List<int>> subscribeNus(String deviceId) {
    final rx = QualifiedCharacteristic(
      deviceId: deviceId,
      serviceId: nusService,
      characteristicId: nusRxChar,
    );
    return _ble.subscribeToCharacteristic(rx);
  }

  /// Send bytes to the NUS TX characteristic.
  Future<void> sendNus(String deviceId, List<int> data) async {
    final tx = QualifiedCharacteristic(
      deviceId: deviceId,
      serviceId: nusService,
      characteristicId: nusTxChar,
    );
    await _ble.writeCharacteristicWithResponse(tx, value: data);
  }

  /// Ensure the required permissions are granted before scanning.
  ///
  /// Hints:
  /// - Android 12+ requires BLUETOOTH_SCAN/CONNECT runtime permissions.
  /// - Older Android versions require Location (coarse/fine) for scanning.
  /// - iOS prompts automatically but exposing bluetooth permission in Info.plist
  ///   and requesting via permission_handler improves UX.
  Future<bool> _ensureBlePermissions() async {
    try {
      if (Platform.isAndroid) {
        // Request Bluetooth + Location to be safe across SDK versions
        final results = await <Permission>[
          Permission.bluetoothScan,
          Permission.bluetoothConnect,
          Permission.locationWhenInUse,
        ].request();
        final granted = results.values.every((s) => s.isGranted);
        return granted;
      }

      if (Platform.isIOS) {
        // CoreBluetooth manages the system prompt, but we also request via PH
        final bt = await Permission.bluetooth.request();
        // Location may not be required for all use-cases; request if your
        // scanning/advertising logic needs it.
        // final loc = await Permission.locationWhenInUse.request();
        return bt.isGranted; // && loc.isGranted; // if you decide to require it
      }

      // Not supported platforms
      return false;
    } catch (_) {
      return false;
    }
  }
}
