import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/material.dart';

class PermissionService {
  static final PermissionService _instance = PermissionService._internal();
  factory PermissionService() => _instance;
  PermissionService._internal();

  /// Request location permissions for SOS functionality
  Future<bool> requestLocationPermission() async {
    try {
      // Request location permission
      PermissionStatus locationStatus = await Permission.location.request();
      
      if (locationStatus == PermissionStatus.granted) {
        return true;
      } else if (locationStatus == PermissionStatus.denied) {
        // Permission denied, show explanation
        return await _showPermissionDialog();
      } else if (locationStatus == PermissionStatus.permanentlyDenied) {
        // Permission permanently denied, redirect to settings
        return await _showSettingsDialog();
      }
      
      return false;
    } catch (e) {
      debugPrint('Error requesting location permission: $e');
      return false;
    }
  }

  /// Check if location permission is granted
  Future<bool> hasLocationPermission() async {
    PermissionStatus status = await Permission.location.status;
    return status == PermissionStatus.granted;
  }

  /// Request background location permission (Android 10+)
  Future<bool> requestBackgroundLocationPermission() async {
    try {
      // First ensure foreground location is granted
      bool hasForegroundPermission = await hasLocationPermission();
      if (!hasForegroundPermission) {
        hasForegroundPermission = await requestLocationPermission();
        if (!hasForegroundPermission) return false;
      }

      // Request background location permission
      PermissionStatus backgroundStatus = await Permission.locationAlways.request();
      return backgroundStatus == PermissionStatus.granted;
    } catch (e) {
      debugPrint('Error requesting background location permission: $e');
      return false;
    }
  }

  /// Show dialog explaining why location permission is needed
  Future<bool> _showPermissionDialog() async {
    // This would need to be called from a widget context
    // For now, just return false and handle in the calling widget
    return false;
  }

  /// Show dialog to redirect user to app settings
  Future<bool> _showSettingsDialog() async {
    // Open app settings
    return await openAppSettings();
  }

  /// Show permission rationale dialog
  static Future<bool> showLocationPermissionDialog(BuildContext context) async {
    return await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Location Permission Required'),
          content: const Text(
            'ResQNow needs access to your location to provide emergency services. This helps emergency responders find you quickly during an SOS alert.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Deny'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Allow'),
            ),
          ],
        );
      },
    ) ?? false;
  }

  /// Show settings dialog when permission is permanently denied
  static Future<bool> showSettingsDialog(BuildContext context) async {
    return await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Permission Required'),
          content: const Text(
            'Location permission is required for emergency services. Please enable it in app settings to use SOS features.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(context).pop(true);
                await openAppSettings();
              },
              child: const Text('Open Settings'),
            ),
          ],
        );
      },
    ) ?? false;
  }
}