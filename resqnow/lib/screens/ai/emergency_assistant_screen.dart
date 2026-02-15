import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../../models/chat_message.dart';
import '../../services/ai/ai_conversation_manager.dart';
import '../../widgets/chat_bubble.dart';

class EmergencyAssistantScreen extends StatefulWidget {
  const EmergencyAssistantScreen({super.key});

  @override
  State<EmergencyAssistantScreen> createState() => _EmergencyAssistantScreenState();
}

class _EmergencyAssistantScreenState extends State<EmergencyAssistantScreen> {
  final List<ChatMessage> _messages = <ChatMessage>[];
  final TextEditingController _input = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late final AiConversationManager _ai;
  late final SpeechToText _speechToText;
  late final FlutterTts _flutterTts;
  
  bool _isListening = false;
  bool _speechEnabled = false;
  bool _isSpeaking = false;
  bool _conversationActive = false; // Track if conversation mode is active
  bool _isProcessingResponse = false; // Track if we're waiting for AI response
  String _currentTranscript = ''; // Store partial speech results

  @override
  void initState() {
    super.initState();
    _ai = AiConversationManager();
    _speechToText = SpeechToText();
    _flutterTts = FlutterTts();
    _initializeSpeech();
    _initializeTts();
    _showWelcomeMessage();
  }

  @override
  void dispose() {
    _input.dispose();
    _scrollController.dispose();
    _flutterTts.stop();
    _speechToText.stop();
    super.dispose();
  }

  void _showWelcomeMessage() {
    // Add welcome message when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final welcomeMessage = ChatMessage(
        id: 'welcome-${DateTime.now().microsecondsSinceEpoch}',
        text: "Hi! What's the emergency?",
        isUser: false,
        timestamp: DateTime.now(),
      );
      
      setState(() => _messages.add(welcomeMessage));
      
      // Speak welcome message and start conversation
      _flutterTts.speak(welcomeMessage.text);
    });
  }

  void _initializeSpeech() async {
    try {
      _speechEnabled = await _speechToText.initialize(
        onError: (error) {
          print('🔴 Speech recognition error: ${error.errorMsg}');
          
          // Handle "no match" and "timeout" errors - just restart listening silently
          if (error.errorMsg == 'error_no_match' || error.errorMsg == 'error_speech_timeout') {
            print('⚠️ ${error.errorMsg} - will restart listening...');
            // Silently restart listening if in conversation mode
            if (_conversationActive && !_isSpeaking && !_isProcessingResponse && mounted) {
              Future.delayed(const Duration(milliseconds: 800), () {
                if (mounted && _conversationActive && !_isListening && !_isProcessingResponse && !_isSpeaking) {
                  print('🔄 Auto-restarting after ${error.errorMsg}');
                  _startListening();
                }
              });
            }
          } else {
            // Show error message for other types of errors
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Speech error: ${error.errorMsg}'),
                  backgroundColor: Colors.red,
                  duration: const Duration(seconds: 2),
                ),
              );
            }
            // Still try to restart
            if (_conversationActive && !_isSpeaking && !_isProcessingResponse && mounted) {
              Future.delayed(const Duration(milliseconds: 1000), () {
                if (mounted && _conversationActive && !_isListening && !_isProcessingResponse) {
                  _startListening();
                }
              });
            }
          }
        },
        onStatus: (status) {
          print('🎤 Speech recognition status: $status');
          if (status == 'done' && _conversationActive && !_isSpeaking && !_isProcessingResponse && mounted) {
            // Only restart listening if not currently processing an AI response
            // Wait a bit longer to ensure TTS has time to start
            Future.delayed(const Duration(milliseconds: 500), () {
              if (mounted && _conversationActive && !_isListening && !_isProcessingResponse && !_isSpeaking) {
                print('🔄 Status done - restarting listening');
                _startListening();
              } else {
                print('⏸️ Not restarting: listening=$_isListening, processing=$_isProcessingResponse, speaking=$_isSpeaking');
              }
            });
          }
        },
      );
      
      if (_speechEnabled) {
        print('✅ Speech recognition initialized successfully');
      } else {
        print('❌ Speech recognition failed to initialize');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Speech recognition not available on this device'),
              backgroundColor: Colors.orange,
              duration: Duration(seconds: 3),
            ),
          );
        }
      }
      
      setState(() {});
    } catch (e) {
      print('❌ Speech initialization error: $e');
      _speechEnabled = false;
      setState(() {});
    }
  }

  void _initializeTts() async {
    await _flutterTts.setLanguage('en-US');
    await _flutterTts.setPitch(1.0);
    await _flutterTts.setSpeechRate(0.6); // Slightly faster for emergency context
    
    // Set up TTS callbacks for speech-to-speech
    _flutterTts.setStartHandler(() {
      print('🔊 TTS started speaking');
      if (mounted) {
        setState(() => _isSpeaking = true);
      }
    });
    
    _flutterTts.setCompletionHandler(() {
      print('✅ TTS finished speaking');
      if (mounted) {
        setState(() => _isSpeaking = false);
        // Auto-start listening after AI finishes speaking if conversation is active
        if (_speechEnabled && _conversationActive) {
          print('🔄 Restarting listening in conversation mode...');
          Future.delayed(const Duration(milliseconds: 800), () {
            if (mounted && _conversationActive && !_isListening && !_isProcessingResponse) {
              print('▶️ Auto-restarting speech recognition');
              _startListening();
            }
          });
        }
      }
    });
    
    _flutterTts.setErrorHandler((msg) {
      print('❌ TTS error: $msg');
      if (mounted) {
        setState(() => _isSpeaking = false);
        // Still restart listening even if TTS had an error
        if (_speechEnabled && _conversationActive) {
          Future.delayed(const Duration(milliseconds: 500), () {
            if (mounted && _conversationActive && !_isListening && !_isProcessingResponse) {
              _startListening();
            }
          });
        }
      }
    });
  }

  void _startListening() async {
    if (!_speechEnabled) {
      print('❌ Cannot start listening - speech not enabled');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Speech recognition not available'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }
    
    print('🎤 Starting to listen... Speak clearly near the microphone');
    
    // Stop any ongoing speech before listening
    await _flutterTts.stop();
    if (mounted) {
      setState(() => _isSpeaking = false);
    }
    
    if (mounted) {
      setState(() {
        _isListening = true;
        _currentTranscript = '';
      });
    }
    
    try {
      await _speechToText.listen(
        onResult: (result) {
          print('📝 Speech result: ${result.recognizedWords} (final: ${result.finalResult})');
          
          if (mounted) {
            setState(() {
              _currentTranscript = result.recognizedWords;
            });
            
            // Show partial transcript in UI while speaking
            if (_currentTranscript.isNotEmpty && _input.text != _currentTranscript) {
              _input.text = _currentTranscript;
              _input.selection = TextSelection.fromPosition(
                TextPosition(offset: _currentTranscript.length),
              );
            }
          }
          
          // Process final result
          if (result.finalResult && result.recognizedWords.trim().isNotEmpty) {
            print('✅ Final speech result: ${result.recognizedWords}');
            _handleUserInput(result.recognizedWords);
          }
        },
        listenFor: const Duration(seconds: 60), // Longer duration - 60 seconds
        pauseFor: const Duration(seconds: 5), // 5 seconds pause to allow user to think
        localeId: 'en_US',
        listenMode: ListenMode.confirmation,
        cancelOnError: false, // Don't cancel on errors like "no match"
        partialResults: true, // Show what's being recognized in real-time
      );
      
      print('✅ Listening started successfully');
    } catch (e) {
      print('❌ Error starting to listen: $e');
      if (mounted) {
        setState(() => _isListening = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to start listening: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _stopListening() async {
    await _speechToText.stop();
    if (mounted) {
      setState(() {
        _isListening = false;
        _currentTranscript = '';
      });
    }
  }

  void _toggleConversation() {
    print('🔄 Toggle conversation - current state: $_conversationActive');
    
    setState(() {
      _conversationActive = !_conversationActive;
    });
    
    if (_conversationActive) {
      // Start continuous conversation mode
      print('▶️ Starting continuous conversation mode');
      _startListening();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('🎤 Listening started!', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 4),
              Text('💡 Speak clearly and close to your microphone'),
              Text('💡 Wait for the beep before speaking'),
            ],
          ),
          duration: Duration(seconds: 4),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      // Stop conversation mode
      print('⏹️ Stopping conversation mode');
      _stopListening();
      _flutterTts.stop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Conversation ended'),
          duration: Duration(seconds: 2),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  Future<void> _handleUserInput(String input) async {
    if (input.trim().isEmpty) return;
    
    // CRITICAL: Stop listening immediately to avoid feedback loop
    print('🛑 Stopping listening before processing input');
    _stopListening();
    
    // Set processing flag to prevent premature restart
    if (mounted) {
      setState(() {
        _isProcessingResponse = true;
        _input.clear();
        _currentTranscript = '';
      });
    }
    
    // Step 1: Add user message
    final userMessage = ChatMessage(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      text: input,
      isUser: true,
      timestamp: DateTime.now(),
    );
    
    if (mounted) {
      setState(() {
        _messages.add(userMessage);
      });
    }
    
    _scrollToBottom();
    
    try {
      // Step 2: Get AI reply with full chat history
      print('📡 Fetching AI reply...');
      final reply = await _ai.getReply(input, _messages);
      
      // Step 3: Add AI message
      final aiMessage = ChatMessage(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        text: reply,
        isUser: false,
        timestamp: DateTime.now(),
      );
      
      if (!mounted) return;
      setState(() => _messages.add(aiMessage));
      
      // Step 4: Scroll to bottom
      _scrollToBottom();
      
      // Step 5: Speak the reply (for speech-to-speech conversation)
      // This will auto-restart listening when done (via TTS completion handler)
      print('🔊 Speaking AI reply...');
      if (mounted) {
        setState(() => _isProcessingResponse = false);
      }
      await _flutterTts.speak(reply);
      print('✅ Speech completed, TTS handler will restart listening');
      
    } catch (e) {
      print('Error getting AI reply: $e');
      
      if (mounted) {
        setState(() => _isProcessingResponse = false);
      }
      
      // Add error message
      final errorMessage = ChatMessage(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        text: "I'm sorry, connection issue. Please call 911 if urgent!",
        isUser: false,
        timestamp: DateTime.now(),
      );
      
      if (!mounted) return;
      setState(() => _messages.add(errorMessage));
      _scrollToBottom();
      await _flutterTts.speak(errorMessage.text);
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendTypedMessage() async {
    await _handleUserInput(_input.text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency Assistant'),
        actions: [
          // Conversation mode toggle
          IconButton(
            icon: Icon(
              _conversationActive ? Icons.stop_circle : Icons.play_circle,
              color: _conversationActive ? Colors.red : null,
            ),
            onPressed: _toggleConversation,
            tooltip: _conversationActive ? 'End conversation' : 'Start conversation',
          ),
          IconButton(
            icon: Icon(_ai.isOnlineAvailable ? Icons.wifi : Icons.wifi_off),
            onPressed: () {
              setState(() {
                _ai.setOnlineMode(!_ai.isOnlineAvailable);
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Switched to ${_ai.currentMode} mode'),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            tooltip: 'Toggle ${_ai.currentMode} mode',
          ),
        ],
      ),
      body: Column(
        children: [
          // Status indicator bar
          if (_isSpeaking || _isListening || _conversationActive)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: _isListening 
                      ? [Colors.red.shade400, Colors.red.shade600]
                      : _isSpeaking
                          ? [Colors.blue.shade400, Colors.blue.shade600]
                          : [Colors.green.shade400, Colors.green.shade600],
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _isListening 
                        ? Icons.mic 
                        : _isSpeaking 
                            ? Icons.volume_up 
                            : Icons.chat_bubble_outline,
                    size: 20,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _isListening 
                          ? 'Listening... ${_currentTranscript.isEmpty ? "Speak now" : _currentTranscript}'
                          : _isSpeaking 
                              ? 'Speaking... (Will resume listening after)'
                              : 'Conversation active - Ready to listen',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: _messages.length,
              itemBuilder: (_, i) => ChatBubble(message: _messages[i]),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Row(
                children: [
                  // Large conversation control button
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: _conversationActive
                            ? [Colors.red.shade400, Colors.red.shade700]
                            : [Colors.green.shade400, Colors.green.shade700],
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: (_conversationActive ? Colors.red : Colors.green).withOpacity(0.4),
                          blurRadius: 8,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: IconButton(
                      onPressed: _speechEnabled ? _toggleConversation : null,
                      icon: Icon(
                        _conversationActive ? Icons.stop : Icons.mic,
                        color: Colors.white,
                        size: 32,
                      ),
                      tooltip: _conversationActive ? 'End conversation' : 'Start conversation',
                      iconSize: 48,
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Text input field (for manual input)
                  Expanded(
                    child: TextField(
                      controller: _input,
                      minLines: 1,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: _conversationActive 
                            ? 'Speaking mode active...' 
                            : 'Type or start conversation...',
                        border: const OutlineInputBorder(),
                        isDense: true,
                        filled: true,
                        fillColor: Colors.grey.shade50,
                        enabled: !_conversationActive,
                      ),
                      onSubmitted: (_) => _sendTypedMessage(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Send button
                  IconButton(
                    onPressed: _conversationActive ? null : _sendTypedMessage,
                    icon: const Icon(Icons.send),
                    tooltip: 'Send',
                    color: Colors.blue,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
