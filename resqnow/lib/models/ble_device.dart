import 'package:flutter/foundation.dart';
import 'package:flutter_reactive_ble/flutter_reactive_ble.dart' show DiscoveredDevice, Uuid;

/// Simple data model representing a BLE device discovered during scanning.
class BleDevice {
  /// Platform-specific device identifier (e.g., MAC on Android, UUID on iOS).
  final String id;

  /// Advertised device name (may be empty when not provided by the peripheral).
  final String name;

  /// Received Signal Strength Indicator. Higher (less negative) means closer.
  final int rssi;

  /// Optional list of service UUIDs this device advertises, as canonical strings.
  final List<String> services;

  const BleDevice({
    required this.id,
    required this.name,
    required this.rssi,
    this.services = const [],
  });

  /// Factory for reconstructing a [BleDevice] from a serializable Map.
  /// Useful when caching scan results or persisting to storage.
  ///
  /// Expected shape:
  /// {
  ///   'id': String,
  ///   'name': String,
  ///   'rssi': int,
  ///   'services': List<String> // optional
  /// }
  factory BleDevice.fromMap(Map<String, dynamic> map) {
    final rawServices = map['services'];
    return BleDevice(
      id: map['id'] as String,
      name: (map['name'] ?? '') as String,
      rssi: (map['rssi'] ?? 0) as int,
      services: rawServices is List
          ? rawServices.map((e) => e.toString()).toList(growable: false)
          : const [],
    );
  }

  /// Factory for constructing a [BleDevice] from the flutter_reactive_ble plugin
  /// scan result type [DiscoveredDevice].
  ///
  /// This maps:
  /// - [DiscoveredDevice.id] -> [id]
  /// - [DiscoveredDevice.name] -> [name]
  /// - [DiscoveredDevice.rssi] -> [rssi]
  /// - [DiscoveredDevice.serviceUuids] -> [services] (as String UUIDs)
  factory BleDevice.fromDiscoveredDevice(DiscoveredDevice device) {
    List<String> serviceStrings = const [];
    // Convert service UUIDs to canonical strings when present
    if (device.serviceUuids.isNotEmpty) {
      serviceStrings = device.serviceUuids.map(_uuidToString).toList(growable: false);
    }

    return BleDevice(
      id: device.id,
      name: device.name,
      rssi: device.rssi,
      services: serviceStrings,
    );
  }

  /// Convert to a serializable Map for storage or transport.
  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'rssi': rssi,
        if (services.isNotEmpty) 'services': List<String>.from(services),
      };

  /// A helpful string representation for debugging/logging.
  @override
  String toString() =>
      'BleDevice(id: $id, name: $name, rssi: $rssi, services: ${services.length})';

  /// Two [BleDevice]s are considered equal when they have the same id, name,
  /// rssi and the same set of services in the same order.
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is BleDevice &&
        other.id == id &&
        other.name == name &&
        other.rssi == rssi &&
        listEquals(other.services, services);
  }

  @override
  int get hashCode => Object.hash(id, name, rssi, Object.hashAll(services));

  /// Optional convenience: create a copy with selective overrides.
  BleDevice copyWith({
    String? id,
    String? name,
    int? rssi,
    List<String>? services,
  }) {
    return BleDevice(
      id: id ?? this.id,
      name: name ?? this.name,
      rssi: rssi ?? this.rssi,
      services: services ?? this.services,
    );
  }
}

String _uuidToString(Uuid uuid) => uuid.toString();
