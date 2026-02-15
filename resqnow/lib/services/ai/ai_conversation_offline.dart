import '../../models/chat_message.dart';

abstract class AiConversation {
  Future<ChatMessage> respond(String prompt);
}

class OfflineAiConversation implements AiConversation {
  OfflineAiConversation();

  @override
  Future<ChatMessage> respond(String prompt) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final reply = await getReply(prompt);
    final now = DateTime.now();
    return ChatMessage(
      id: 'ai-${now.millisecondsSinceEpoch}',
      text: reply,
      isUser: false,
      timestamp: now,
    );
  }

  /// Provides scripted emergency response guidance based on user input
  Future<String> getReply(String userInput) async {
    // Convert to lowercase for case-insensitive matching
    final input = userInput.toLowerCase();
    
    // Critical situations - highest priority
    if (input.contains('not breathing') || 
        input.contains('unconscious') || 
        input.contains('cardiac arrest') ||
        input.contains('heart attack') ||
        input.contains('choking')) {
      return _getCriticalGuidance(input);
    }
    
    // Moderate situations - requires attention
    if (input.contains('fracture') || 
        input.contains('accident') || 
        input.contains('bleeding') ||
        input.contains('burn') ||
        input.contains('injury')) {
      return _getModerateGuidance(input);
    }
    
    // Low severity - general reassurance
    return _getLowSeverityGuidance();
  }
  
  String _getCriticalGuidance(String input) {
    if (input.contains('not breathing')) {
      return """🚨 CRITICAL: Person not breathing detected (Severity: HIGH)

IMMEDIATE ACTIONS:
1. Call emergency services (911/108) NOW
2. Check for pulse at neck (carotid artery)
3. If no pulse, start CPR immediately:
   - Place hands on center of chest
   - Push hard and fast, 2 inches deep
   - 30 compressions, then 2 rescue breaths
   - Continue until help arrives

Stay on the line with emergency services for guidance.""";
    }
    
    if (input.contains('unconscious')) {
      return """🚨 CRITICAL: Unconscious person detected (Severity: HIGH)

IMMEDIATE ACTIONS:
1. Call emergency services (911/108) NOW
2. Check if person is breathing
3. If breathing: Place in recovery position (on side)
4. If not breathing: Start CPR
5. Do NOT move if possible spinal injury
6. Monitor breathing and pulse continuously

Emergency help is on the way. Stay calm and follow dispatcher instructions.""";
    }
    
    return """🚨 CRITICAL EMERGENCY detected (Severity: HIGH)

1. Call emergency services IMMEDIATELY
2. Stay with the person
3. Follow emergency dispatcher instructions
4. Do not leave the person alone
5. Be prepared to provide CPR if needed

Help is on the way.""";
  }
  
  String _getModerateGuidance(String input) {
    if (input.contains('fracture')) {
      return """⚠️ MODERATE: Possible fracture detected (Severity: MODERATE)

IMMEDIATE ACTIONS:
1. Do NOT move the injured area
2. Apply ice wrapped in cloth (not direct contact)
3. Immobilize the area with splints if available
4. Elevate if possible and safe
5. Seek medical attention immediately
6. Watch for signs of shock

If bone is protruding or severe pain, call emergency services.""";
    }
    
    if (input.contains('bleeding')) {
      return """⚠️ MODERATE: Bleeding detected (Severity: MODERATE)

IMMEDIATE ACTIONS:
1. Apply direct pressure with clean cloth
2. Elevate the wound above heart level if possible
3. Do NOT remove embedded objects
4. If bleeding soaks through, add more cloth on top
5. Seek medical attention if bleeding doesn't stop

For severe bleeding, call emergency services immediately.""";
    }
    
    return """⚠️ MODERATE SITUATION detected (Severity: MODERATE)

1. Assess the situation carefully
2. Apply basic first aid principles
3. Seek medical attention if condition worsens
4. Monitor the person closely
5. Call emergency services if situation becomes critical

Stay calm and take appropriate action.""";
  }
  
  String _getLowSeverityGuidance() {
    return """💙 GENERAL GUIDANCE (Severity: LOW)

I'm here to help with emergency situations. While this doesn't seem immediately critical, here's what you can do:

1. Stay calm and assess the situation
2. Apply basic first aid if needed
3. Monitor for any changes in condition
4. Seek medical advice if you're concerned
5. Call emergency services if situation worsens

For specific emergency guidance, describe the symptoms or situation in detail.

Remember: When in doubt, it's always better to seek professional medical help.""";
  }
}
