import 'package:flutter/material.dart';
import '../../models/ble_device.dart';

class BleDeviceTile extends StatelessWidget {
  final BleDevice device;
  final VoidCallback? onTap;

  const BleDeviceTile({super.key, required this.device, this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: CircleAvatar(
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        child: const Icon(Icons.bluetooth, size: 20),
      ),
      title: Text(
        device.name.isNotEmpty ? device.name : 'Unknown Device',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        'RSSI: ${device.rssi}  •  ${device.id}',
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
