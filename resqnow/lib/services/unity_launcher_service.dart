import 'package:flutter/services.dart';
import 'dart:io' show Platform;

class UnityLauncherService {
  static const platform = MethodChannel('com.resqnow/app_launcher');

  static Future<void> openUnityApp() async {
    if (!Platform.isAndroid) {
      print('Unity app launcher is only available on Android');
      return;
    }

    try {
      print('🚀 Opening app selector or launching saved app...');
      final result = await platform.invokeMethod('showAppChooser');
      print('✅ Result: $result');
    } on PlatformException catch (e) {
      print('❌ Failed: ${e.message}');
      rethrow;
    }
  }
  
  static Future<void> resetSavedApp() async {
    if (!Platform.isAndroid) {
      return;
    }

    try {
      print('🔄 Resetting saved AR app...');
      await platform.invokeMethod('resetSavedApp');
      print('✅ Saved app reset');
    } on PlatformException catch (e) {
      print('❌ Failed to reset: ${e.message}');
      rethrow;
    }
  }
}
