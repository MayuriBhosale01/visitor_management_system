// //working code with oneSignal / PlayerId Generated and Shared to backend------------29/08/2025--------
import 'package:flutter/material.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:visitor_management_system/Controller/app_constants.dart';

class OneSignalService {
  static String? _playerId;
  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) return;
    
    try {
      // Enable verbose logging
      await OneSignal.Debug.setLogLevel(OSLogLevel.verbose);
      
      // Initialize SDK
      OneSignal.initialize(AppConstants.oneSignalAppId);
      
      // Request permission
      final permission = await OneSignal.Notifications.requestPermission(true);
      if (!permission) {
        debugPrint('Notification permission denied');
        return;
      }
      
      // Get current state
      final pushState = await OneSignal.User.pushSubscription;
      _playerId = pushState.id;
      debugPrint('Initial Player ID: $_playerId');
      
      // Listen for changes
      OneSignal.User.pushSubscription.addObserver((state) {
        _playerId = state.current.id;
        debugPrint('Player ID updated: $_playerId');
      });
      
      _initialized = true;
    } catch (e) {
      debugPrint('OneSignal initialization error: $e');
    }
  }

  static Future<String?> getPlayerId({int retries = 3}) async {
    if (!_initialized) await initialize();
    
    // If we don't have ID yet, wait and retry
    int attempts = 0;
    while (_playerId == null && attempts < retries) {
      await Future.delayed(const Duration(seconds: 1));
      attempts++;
      debugPrint('Waiting for Player ID (attempt $attempts)');
    }
    
    return _playerId;
  }
}
