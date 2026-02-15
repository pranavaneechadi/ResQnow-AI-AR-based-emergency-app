import 'package:flutter/material.dart';

import '../../models/ble_device.dart';
import '../../services/ble_service.dart';
import 'ble_chat_screen.dart';
import 'ble_device_tile.dart';

class BleScanScreen extends StatefulWidget {
  const BleScanScreen({super.key});

  @override
  State<BleScanScreen> createState() => _BleScanScreenState();
}

class _BleScanScreenState extends State<BleScanScreen> {
  final List<BleDevice> _devices = [];
  late final BleService _ble;

  @override
  void initState() {
    super.initState();
    _ble = BleService.instance;
    // Subscribe to discovered devices stream (optional)
    _ble.deviceStream.listen((d) {
      if (!mounted) return;
      setState(() {
        // De-dupe by id while updating most recent RSSI/name
        final idx = _devices.indexWhere((e) => e.id == d.id);
        if (idx >= 0) {
          _devices[idx] = d;
        } else {
          _devices.add(d);
        }
      });
    });
  }

  @override
  void dispose() {
    _ble.stopScan();
    super.dispose();
  }

  Future<void> _toggleScan() async {
    if (_ble.isScanning) {
      await _ble.stopScan();
      setState(() {});
      return;
    }

    // Reset list for a fresh session
    setState(() => _devices.clear());

    await _ble.startScan(onDevice: (d) {
      // Optional immediate handling per device; stream listener also updates UI
    });
    setState(() {});
  }

  void _onDeviceTap(BleDevice d) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BleChatScreen(device: d),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nearby Devices'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _toggleScan,
                    icon: Icon(_ble.isScanning ? Icons.stop : Icons.play_arrow),
                    label: Text(_ble.isScanning ? 'Stop Scan' : 'Start Scan'),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: _devices.isEmpty
                ? Center(
                    child: Text(
                      _ble.isScanning
                          ? 'Scanning...'
                          : 'No devices found. Tap Start Scan.',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  )
                : ListView.separated(
                    itemCount: _devices.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final d = _devices[index];
                      return BleDeviceTile(
                        device: d,
                        onTap: () => _onDeviceTap(d),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
