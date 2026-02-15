import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

/// Simple, readable exception for user service operations.
class UserServiceFailure implements Exception {
  final String message;
  const UserServiceFailure(this.message);
  @override
  String toString() => message;
}

class UserService {
  // Firestore instance
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Collection name for users
  final String _usersCollection = 'users';

  // Create or update a user document.
  // Uses user's UID as document ID for stable lookups.
  Future<void> createOrUpdateUser(UserModel user) async {
    try {
      await _firestore
          .collection(_usersCollection)
          .doc(user.id)
          // Using merge keeps any existing fields that aren't provided.
          .set(user.toMap(), SetOptions(merge: true));
    } on FirebaseException catch (e) {
      throw UserServiceFailure(_mapFirestoreError('saving user', e));
    } catch (e) {
      throw UserServiceFailure('Failed saving user. Please try again.');
    }
  }

  // Fetch a single user by ID. Returns null if no document exists.
  Future<UserModel?> getUser(String id) async {
    try {
      final doc = await _firestore.collection(_usersCollection).doc(id).get();
      if (doc.exists && doc.data() != null) {
        return UserModel.fromMap(doc.data()!, doc.id);
      }
      return null;
    } on FirebaseException catch (e) {
      throw UserServiceFailure(_mapFirestoreError('fetching user', e));
    } catch (e) {
      throw UserServiceFailure('Failed fetching user. Please retry.');
    }
  }

  // Update only the emergencyContacts array for a given user.
  Future<void> updateEmergencyContacts(String userId, List<String> contacts) async {
    try {
      await _firestore
          .collection(_usersCollection)
          .doc(userId)
          .update({'emergencyContacts': contacts});
    } on FirebaseException catch (e) {
      throw UserServiceFailure(_mapFirestoreError('updating emergency contacts', e));
    } catch (e) {
      throw UserServiceFailure('Failed updating emergency contacts. Try again.');
    }
  }

  // Stream real-time updates for a user profile.
  // Emits a UserModel when the document exists; null when it does not.
  // Note: returning nullable here to align with current callers.
  Stream<UserModel?> streamUser(String id) {
    return _firestore
        .collection(_usersCollection)
        .doc(id)
        .snapshots()
        .map((doc) {
      if (doc.exists && doc.data() != null) {
        return UserModel.fromMap(doc.data()!, doc.id);
      }
      return null;
    });
  }

  // Map Firestore errors to readable messages.
  String _mapFirestoreError(String action, FirebaseException e) {
    switch (e.code) {
      case 'permission-denied':
        return 'Permission denied while $action.';
      case 'unavailable':
        return 'Service temporarily unavailable while $action. Please retry.';
      case 'not-found':
        return 'Requested resource was not found while $action.';
      case 'already-exists':
        return 'Resource already exists while $action.';
      case 'cancelled':
        return 'Operation was cancelled while $action.';
      case 'deadline-exceeded':
        return 'Operation timed out while $action. Check your connection.';
      case 'unauthenticated':
        return 'You must be signed in before $action.';
      default:
        return e.message?.trim().isNotEmpty == true
            ? e.message!.trim()
            : 'An unknown error occurred while $action.';
    }
  }
}
