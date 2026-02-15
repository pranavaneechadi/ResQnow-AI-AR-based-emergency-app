import 'package:flutter/material.dart';
import '../models/ble_device.dart';

class BleDeviceTile extends StatelessWidget {
  final BleDevice device;
  final VoidCallback onTap;

  const BleDeviceTile({
    super.key,
    required this.device,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final signal = _signalForRssi(device.rssi);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                child: const Icon(Icons.bluetooth, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      device.name.isNotEmpty ? device.name : device.id,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'RSSI: ${device.rssi}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Icon(
                signal.icon,
                color: signal.color,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  _SignalVisual _signalForRssi(int rssi) {
    // Typical thresholds: -50 excellent, -60 good, -70 fair, -80 weak, <-90 very weak
    if (rssi >= -60) {
      return _SignalVisual(Icons.network_cell, Colors.green);
    } else if (rssi >= -70) {
      return _SignalVisual(Icons.network_cell_outlined, Colors.lightGreen);
    } else if (rssi >= -80) {
      return _SignalVisual(Icons.signal_cellular_alt, Colors.orange);
    } else {
      return _SignalVisual(Icons.signal_cellular_alt_1_bar, Colors.redAccent);
    }
  }
}

class _SignalVisual {
  final IconData icon;
  final Color color;
  const _SignalVisual(this.icon, this.color);
}
