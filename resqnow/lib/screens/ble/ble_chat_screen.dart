import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_reactive_ble/flutter_reactive_ble.dart';

import '../../models/ble_device.dart';
import '../../services/ble_service.dart';

class BleChatScreen extends StatefulWidget {
  final BleDevice device;
  const BleChatScreen({super.key, required this.device});

  @override
  State<BleChatScreen> createState() => _BleChatScreenState();
}

class _BleChatScreenState extends State<BleChatScreen> {
  final BleService _ble = BleService.instance;
  final TextEditingController _textController = TextEditingController();
  final List<_ChatMessage> _messages = [];

  StreamSubscription<ConnectionStateUpdate>? _connSub;
  StreamSubscription<List<int>>? _rxSub;
  bool _connecting = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _connectAndSubscribe();
  }

  @override
  void dispose() {
    _textController.dispose();
    _rxSub?.cancel();
    _connSub?.cancel();
    _ble.disconnect(widget.device.id);
    super.dispose();
  }

  Future<void> _connectAndSubscribe() async {
    setState(() {
      _connecting = true;
      _error = null;
    });

    try {
      // Stop scanning if running to speed up connection
      await _ble.stopScan();

      final connStream = _ble.connect(widget.device.id);
      _connSub = connStream.listen((update) async {
        if (!mounted) return;
        if (update.connectionState == DeviceConnectionState.connected) {
          setState(() => _connecting = false);
          // Subscribe to NUS RX notifications
          _rxSub?.cancel();
          _rxSub = _ble.subscribeNus(widget.device.id).listen((bytes) {
            if (!mounted) return;
            final txt = utf8.decode(bytes, allowMalformed: true);
            setState(() {
              _messages.add(_ChatMessage(text: txt, isLocal: false));
            });
          }, onError: (e) {
            if (!mounted) return;
            setState(() {
              _error = 'Notify error: $e';
            });
          });
        } else if (update.connectionState == DeviceConnectionState.disconnected) {
          if (!mounted) return;
          setState(() {
            _connecting = false;
            _error ??= 'Disconnected';
          });
        }
      }, onError: (e) {
        if (!mounted) return;
        setState(() {
          _connecting = false;
          _error = 'Connection error: $e';
        });
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _connecting = false;
        _error = e.toString();
      });
    }
  }

  Future<void> _send() async {
    final text = _textController.text.trim();
    if (text.isEmpty || !_ble.isConnected || _ble.connectedDeviceId != widget.device.id) {
      return;
    }
    _textController.clear();
    setState(() {
      _messages.add(_ChatMessage(text: text, isLocal: true));
    });
    try {
      await _ble.sendNus(widget.device.id, utf8.encode(text));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Send failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.device.name.isNotEmpty ? widget.device.name : widget.device.id),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _connectAndSubscribe,
            tooltip: 'Reconnect',
          ),
        ],
      ),
      body: Column(
        children: [
          if (_connecting) const LinearProgressIndicator(minHeight: 2),
          if (_error != null)
            Container(
              width: double.infinity,
              color: Theme.of(context).colorScheme.errorContainer,
              padding: const EdgeInsets.all(8),
              child: Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.onErrorContainer),
              ),
            ),
          Expanded(
            child: _messages.isEmpty
                ? Center(
                    child: Text(
                      _connecting
                          ? 'Connecting to device...'
                          : 'No messages yet. Type below to send.',
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final m = _messages[index];
                      return Align(
                        alignment: m.isLocal ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                          decoration: BoxDecoration(
                            color: m.isLocal
                                ? Theme.of(context).colorScheme.primaryContainer
                                : Theme.of(context).colorScheme.surfaceVariant,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(m.text),
                        ),
                      );
                    },
                  ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _textController,
                      decoration: const InputDecoration(
                        hintText: 'Type a message',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: _send,
                    icon: const Icon(Icons.send),
                    label: const Text('Send'),
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}

class _ChatMessage {
  final String text;
  final bool isLocal;
  _ChatMessage({required this.text, required this.isLocal});
}
