import 'package:cloud_firestore/cloud_firestore.dart';

class SOSModel {
  final String? id;
  final String userId;
  final double latitude;
  final double longitude;
  final String severity;
  final DateTime timestamp;
  final String? responderId;
  final String? responderName;

  const SOSModel({
    this.id,
    required this.userId,
    required this.latitude,
    required this.longitude,
    required this.severity,
    required this.timestamp,
    this.responderId,
    this.responderName,
  });

  factory SOSModel.fromMap(Map<String, dynamic> map, String id) {
    // Support both nested 'responder' object and absent responder data
    final Map<String, dynamic>? responder =
        map['responder'] is Map<String, dynamic>
            ? map['responder'] as Map<String, dynamic>
            : null;
    return SOSModel(
      id: id,
      userId: map['userId'] as String,
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
      severity: map['severity'] as String,
      timestamp: (map['timestamp'] as Timestamp).toDate(),
      responderId: responder != null ? responder['userId'] as String? : null,
      responderName: responder != null ? responder['name'] as String? : null,
    );
  }

  Map<String, dynamic> toMap() {
    final data = {
      'userId': userId,
      'latitude': latitude,
      'longitude': longitude,
      'severity': severity,
      'timestamp': Timestamp.fromDate(timestamp),
    };
    if (responderId != null || responderName != null) {
      data['responder'] = {
        if (responderId != null) 'userId': responderId,
        if (responderName != null) 'name': responderName,
      };
    }
    return data;
  }

  SOSModel copyWith({
    String? id,
    String? userId,
    double? latitude,
    double? longitude,
    String? severity,
    DateTime? timestamp,
    String? responderId,
    String? responderName,
  }) {
    return SOSModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      severity: severity ?? this.severity,
      timestamp: timestamp ?? this.timestamp,
      responderId: responderId ?? this.responderId,
      responderName: responderName ?? this.responderName,
    );
  }
}
