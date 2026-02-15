import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/sos_model.dart';
import '../../services/sos_service.dart';

class SOSDetailScreen extends StatefulWidget {
  final SOSModel sosModel;

  const SOSDetailScreen({
    super.key,
    required this.sosModel,
  });

  @override
  State<SOSDetailScreen> createState() => _SOSDetailScreenState();
}

class _SOSDetailScreenState extends State<SOSDetailScreen> {
  bool _isResponding = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SOS Alert Details'),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<SOSModel?>(
        stream: _sosStream(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    'Error loading SOS details',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    snapshot.error.toString(),
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          final sos = snapshot.data ?? widget.sosModel;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSeverityCard(sos),
                const SizedBox(height: 16),
                _buildLocationCard(sos),
                const SizedBox(height: 16),
                _buildTimestampCard(sos),
                const SizedBox(height: 16),
                _buildResponderCard(sos),
                const SizedBox(height: 24),
                if (sos.responderId == null) 
                  _buildRespondButton(sos)
                else
                  _buildNavigationSection(sos),
              ],
            ),
          );
        },
      ),
    );
  }

  Stream<SOSModel?> _sosStream() {
    if (widget.sosModel.id == null) return Stream.value(widget.sosModel);
    
    return SOSService.instance.streamSOS().map((allSos) {
      try {
        return allSos.firstWhere((sos) => sos.id == widget.sosModel.id);
      } catch (e) {
        return widget.sosModel; // Fallback to original if not found
      }
    });
  }

  Widget _buildSeverityCard(SOSModel sos) {
    Color severityColor;
    IconData severityIcon;
    
    switch (sos.severity.toLowerCase()) {
      case 'critical':
        severityColor = Colors.red;
        severityIcon = Icons.warning;
        break;
      case 'high':
        severityColor = Colors.orange;
        severityIcon = Icons.priority_high;
        break;
      case 'medium':
        severityColor = Colors.yellow[700]!;
        severityIcon = Icons.info;
        break;
      case 'low':
        severityColor = Colors.green;
        severityIcon = Icons.check_circle;
        break;
      default:
        severityColor = Colors.grey;
        severityIcon = Icons.help;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(severityIcon, color: severityColor, size: 32),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Severity Level',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  Text(
                    sos.severity.toUpperCase(),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: severityColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationCard(SOSModel sos) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.location_on, color: Colors.blue, size: 32),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Location',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Lat: ${sos.latitude.toStringAsFixed(6)}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      Text(
                        'Lng: ${sos.longitude.toStringAsFixed(6)}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _openGoogleMapsNavigation(sos.latitude, sos.longitude),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: const Icon(Icons.map),
                label: const Text(
                  'View Location on Map',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimestampCard(SOSModel sos) {
    final timeDiff = DateTime.now().difference(sos.timestamp);
    String timeAgo;
    
    if (timeDiff.inDays > 0) {
      timeAgo = '${timeDiff.inDays} day${timeDiff.inDays == 1 ? '' : 's'} ago';
    } else if (timeDiff.inHours > 0) {
      timeAgo = '${timeDiff.inHours} hour${timeDiff.inHours == 1 ? '' : 's'} ago';
    } else if (timeDiff.inMinutes > 0) {
      timeAgo = '${timeDiff.inMinutes} minute${timeDiff.inMinutes == 1 ? '' : 's'} ago';
    } else {
      timeAgo = 'Just now';
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.access_time, color: Colors.grey, size: 32),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Alert Time',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    timeAgo,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${sos.timestamp.day}/${sos.timestamp.month}/${sos.timestamp.year} at ${sos.timestamp.hour.toString().padLeft(2, '0')}:${sos.timestamp.minute.toString().padLeft(2, '0')}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResponderCard(SOSModel sos) {
    if (sos.responderId == null) {
      return Card(
        color: Colors.orange[50],
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const Icon(Icons.person_search, color: Colors.orange, size: 32),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Response Status',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Awaiting Response',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.orange[700],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'No one has responded yet',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      color: Colors.green[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 32),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Response Status',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Help is on the way!',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.green[700],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Responder: ${sos.responderName ?? 'Unknown'}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRespondButton(SOSModel sos) {
    final currentUser = FirebaseAuth.instance.currentUser;
    
    if (currentUser == null) {
      return const Card(
        color: Colors.grey,
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Center(
            child: Text(
              'Please sign in to respond to this alert',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ),
      );
    }

    // Don't show respond button if this is the user's own SOS
    if (currentUser.uid == sos.userId) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: _isResponding
            ? null
            : () async {
                if (sos.id == null) {
                  _showErrorSnackBar('Cannot respond to this alert');
                  return;
                }

                setState(() {
                  _isResponding = true;
                });

                try {
                  await SOSService.instance.respondToSosTransactional(sos.id!);
                  if (!mounted) return;
                  
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('You are responding to this SOS'),
                      backgroundColor: Colors.green,
                    ),
                  );
                  
                  // Automatically open navigation after responding
                  await Future.delayed(const Duration(milliseconds: 500));
                  if (mounted) {
                    _openGoogleMapsNavigation(sos.latitude, sos.longitude);
                  }
                } catch (e) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                } finally {
                  if (mounted) {
                    setState(() {
                      _isResponding = false;
                    });
                  }
                }
              },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: _isResponding
            ? const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                  SizedBox(width: 12),
                  Text('Responding...'),
                ],
              )
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.emergency, size: 24),
                  SizedBox(width: 12),
                  Text(
                    "I'LL RESPOND",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildNavigationSection(SOSModel sos) {
    final currentUser = FirebaseAuth.instance.currentUser;
    final isResponder = currentUser?.uid == sos.responderId;
    
    return Column(
      children: [
        if (isResponder)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.blue.shade200),
            ),
            child: Row(
              children: [
                Icon(Icons.navigation, color: Colors.blue.shade700, size: 32),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'You are responding',
                        style: TextStyle(
                          color: Colors.blue.shade900,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        'Navigate to the emergency location',
                        style: TextStyle(
                          color: Colors.blue.shade700,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton.icon(
            onPressed: () => _openGoogleMapsNavigation(sos.latitude, sos.longitude),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.map, size: 28),
            label: const Text(
              'View Location on Map',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  Future<void> _openGoogleMapsNavigation(double latitude, double longitude) async {
    // Universal geo intent that works with any map app
    final geoUrl = Uri.parse('geo:$latitude,$longitude?q=$latitude,$longitude');
    
    try {
      if (await canLaunchUrl(geoUrl)) {
        await launchUrl(geoUrl, mode: LaunchMode.externalApplication);
        print('✅ Opened location in map app');
      } else {
        // Fallback to Google Maps web URL
        final webUrl = Uri.parse(
          'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude'
        );
        await launchUrl(webUrl, mode: LaunchMode.externalApplication);
        print('✅ Opened in browser');
      }
    } catch (e) {
      print('❌ Error opening maps: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to open map: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
