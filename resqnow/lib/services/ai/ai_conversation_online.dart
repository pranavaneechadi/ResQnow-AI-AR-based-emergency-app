import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import '../../models/chat_message.dart';
import '../sos_service.dart';

class AiConversationOnline {
  // Replace with your actual backend URL when deployed
  final String endpoint = "https://resqnow2.onrender.com/assist";
  // For local development: "http://localhost:8000/assist"

  /// Get current location with proper error handling
  Future<Position?> _getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        print('Location services are disabled');
        return null;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          print('Location permissions denied');
          return null;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        print('Location permissions permanently denied');
        return null;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      return position;
    } catch (e) {
      print('Error getting location: $e');
      return null;
    }
  }

  /// Sends user input and chat history to the AI backend and returns the response
  /// 
  /// Automatically creates SOS alert if the AI detects medium or high severity
  /// emergency conditions with real location data
  Future<Map<String, dynamic>> getReplyWithSeverity(
      String userInput, List<ChatMessage> history) async {
    try {
      // Build request body with user input and chat history
      final body = {
        "input": userInput,
        "history": history
            .map((m) => {
                  "role": m.isUser ? "user" : "assistant",
                  "content": m.text,
                })
            .toList(),
      };

      // Make POST request to backend
      final res = await http.post(
        Uri.parse(endpoint),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);

        // Check severity and automatically create SOS if medium or high
        final severity = data["severity"] as String?;
        if (severity == "high" || severity == "moderate") {
          // Get real location
          Position? position = await _getCurrentLocation();
          
          if (position != null) {
            try {
              // Create SOS alert with real location
              await SOSService.instance.createSos(
                severity: severity == "high" ? "high" : "medium",
                latitude: position.latitude,
                longitude: position.longitude,
              );
              print('✅ SOS alert created successfully with severity: $severity at (${position.latitude}, ${position.longitude})');
            } catch (e) {
              print('❌ Failed to create SOS alert: $e');
            }
          } else {
            print('⚠️ Could not get location for SOS alert');
            // Still try to create SOS without exact location
            try {
              await SOSService.instance.createSos(
                severity: severity == "high" ? "high" : "medium",
                latitude: 0.0,
                longitude: 0.0,
              );
              print('⚠️ SOS alert created without location');
            } catch (e) {
              print('❌ Failed to create SOS alert: $e');
            }
          }
        }

        // Return both reply and severity
        return {
          "reply": data["reply"] ?? "I'm here with you, stay calm.",
          "severity": severity ?? "low",
        };
      } else {
        print('Backend error: ${res.statusCode} - ${res.body}');
        return {
          "reply":
              "I'm having trouble connecting. Call 911 if this is urgent!",
          "severity": "low",
        };
      }
    } catch (e) {
      // Handle network or parsing errors
      print('Online AI failed: $e');
      return {
        "reply": "Connection issue. Please call 911 immediately if urgent!",
        "severity": "low",
      };
    }
  }

  /// Legacy method for backward compatibility
  Future<String> getReply(String userInput, List<ChatMessage> history) async {
    final result = await getReplyWithSeverity(userInput, history);
    return result["reply"] as String;
  }
}