import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/sos_model.dart';

/// Exception for SOS service operations with user-friendly messages.
class SOSException implements Exception {
  final String message;
  const SOSException(this.message);
  @override
  String toString() => message;
}

class SOSService {
  SOSService._();
  static final SOSService instance = SOSService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String _collection = 'sos_alerts';

  /// Convenience method to create an SOS using the current authenticated user.
  ///
  /// This stores fields consistent with [SOSModel]/existing reads:
  /// - userId, latitude, longitude, severity, timestamp (server)
  /// - responder is omitted until someone responds
  Future<void> createSos({
    required String severity,
    required double latitude,
    required double longitude,
  }) async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      throw const SOSException('User not logged in');
    }

    try {
      await _firestore.collection(_collection).add({
        'userId': currentUser.uid,
        'severity': severity,
        'latitude': latitude,
        'longitude': longitude,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      throw SOSException(_mapFirebaseError(e));
    } catch (e) {
      throw const SOSException('Failed to create SOS. Please try again.');
    }
  }

  /// Create a new SOS alert in Firestore.
  Future<String> createSOS(SOSModel sos) async {
    try {
      final docRef = await _firestore.collection(_collection).add(sos.toMap());
      return docRef.id;
    } on FirebaseException catch (e) {
      throw SOSException(_mapFirebaseError(e));
    } catch (e) {
      throw const SOSException('Failed to create SOS alert. Please try again.');
    }
  }

  /// Respond to an SOS by setting the responder information.
  /// This updates the SOS document with a nested `responder` map containing
  /// the responder's `userId` and `name`.
  Future<void> respondToSos(
      String sosId, String responderId, String responderName) async {
    try {
      await _firestore.collection(_collection).doc(sosId).update({
        'responder': {
          'userId': responderId,
          'name': responderName,
        },
      });
    } on FirebaseException catch (e) {
      throw SOSException(_mapFirebaseError(e));
    } catch (e) {
      throw const SOSException('Failed to respond to SOS. Please try again.');
    }
  }

  /// Transactionally respond to an SOS using the currently authenticated user.
  ///
  /// - Ensures only one responder can claim an SOS (first write wins).
  /// - Throws [SOSException] if the user isn't logged in, the SOS isn't found,
  ///   or it has already been claimed.
  /// - Updates fields:
  ///   - `responder`: { `userId`, `name` }
  ///   - `responderAt`: server timestamp (audit)
  Future<void> respondToSosTransactional(String sosId) async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      throw const SOSException('User not logged in');
    }

    final sosRef = _firestore.collection(_collection).doc(sosId);

    try {
      await _firestore.runTransaction((tx) async {
        final snap = await tx.get(sosRef);
        if (!snap.exists) {
          throw const SOSException('SOS not found');
        }

  final data = snap.data();
        final existingResponder = data?['responder'];
        if (existingResponder is Map<String, dynamic> &&
            (existingResponder['userId'] != null)) {
          throw const SOSException('Already claimed');
        }

        final responderName = currentUser.displayName ??
            currentUser.email ??
            'Anonymous';

        tx.update(sosRef, {
          'responder': {
            'userId': currentUser.uid,
            'name': responderName,
          },
          'responderAt': FieldValue.serverTimestamp(),
        });
      });
    } on SOSException {
      rethrow;
    } on FirebaseException catch (e) {
      throw SOSException(_mapFirebaseError(e));
    } catch (e) {
      throw const SOSException('Failed to respond to SOS. Please try again.');
    }
  }

  /// Stream of all SOS alerts ordered by timestamp (most recent first).
  Stream<List<SOSModel>> streamSOS() {
    try {
      return _firestore
          .collection(_collection)
          .orderBy('timestamp', descending: true)
          .snapshots()
          .map((snapshot) {
        return snapshot.docs.map((doc) {
          return SOSModel.fromMap(doc.data(), doc.id);
        }).toList();
      });
    } on FirebaseException catch (e) {
      throw SOSException(_mapFirebaseError(e));
    } catch (e) {
      throw const SOSException('Failed to load SOS alerts.');
    }
  }

  /// Get a specific SOS alert by ID.
  Future<SOSModel?> getSOS(String id) async {
    try {
      final doc = await _firestore.collection(_collection).doc(id).get();
      if (doc.exists && doc.data() != null) {
        return SOSModel.fromMap(doc.data()!, doc.id);
      }
      return null;
    } on FirebaseException catch (e) {
      throw SOSException(_mapFirebaseError(e));
    } catch (e) {
      throw const SOSException('Failed to load SOS alert.');
    }
  }

  /// Map Firebase errors to user-friendly messages.
  String _mapFirebaseError(FirebaseException e) {
    switch (e.code) {
      case 'permission-denied':
        return 'Permission denied. Please check your access rights.';
      case 'unavailable':
        return 'Service temporarily unavailable. Please try again.';
      case 'deadline-exceeded':
        return 'Request timed out. Please check your connection.';
      case 'resource-exhausted':
        return 'Service quota exceeded. Please try again later.';
      case 'cancelled':
        return 'Operation was cancelled.';
      case 'not-found':
        return 'Requested data not found.';
      default:
        return e.message?.trim().isNotEmpty == true
            ? e.message!.trim()
            : 'An error occurred (${e.code}).';
    }
  }
}
