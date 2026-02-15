class UserModel {
  // Firebase UID - unique identifier from Firebase Authentication
  final String id;
  
  // User's display name
  final String name;
  
  // User's email address
  final String email;
  
  // List of emergency contact phone numbers or emails
  final List<String> emergencyContacts;

  // Constructor with all fields required
  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.emergencyContacts,
  });

  // Factory method to create UserModel from Firestore document
  // Takes a Map from Firestore and the document ID (Firebase UID)
  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    return UserModel(
      id: id, // Use the provided document ID as Firebase UID
      name: map['name'] ?? '', // Fallback to empty string if missing
      email: map['email'] ?? '', // Fallback to empty string if missing
      emergencyContacts: List<String>.from(map['emergencyContacts'] ?? []), // Fallback to empty list if missing
    );
  }

  // Convert UserModel to Map for saving to Firestore
  // Note: id is not included as it's stored as the document ID in Firestore
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'emergencyContacts': emergencyContacts,
    };
  }
}
