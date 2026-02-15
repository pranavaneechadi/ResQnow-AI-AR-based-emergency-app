import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class DeepgramService {
  final String apiKey;
  final String _baseUrl = 'https://api.deepgram.com/v1/listen';
  
  DeepgramService({required this.apiKey});

  /// Transcribe audio bytes using Deepgram API
  Future<String> transcribeAudio(Uint8List audioBytes) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl?model=nova-2&language=en&punctuate=true'),
        headers: {
          'Authorization': 'Token $apiKey',
          'Content-Type': 'audio/wav',
        },
        body: audioBytes,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final transcript = data['results']?['channels']?[0]?['alternatives']?[0]?['transcript'] as String?;
        return transcript ?? '';
      } else {
        print('Deepgram API error: ${response.statusCode} - ${response.body}');
        return '';
      }
    } catch (e) {
      print('Deepgram transcription error: $e');
      return '';
    }
  }

  /// Stream transcription for real-time speech-to-text
  /// Note: For real-time streaming, you'd need WebSocket implementation
  /// This is a placeholder for batch transcription
  Future<String> transcribeFile(String filePath) async {
    // This would need implementation based on your audio recording setup
    // For now, returns empty string
    return '';
  }
}
