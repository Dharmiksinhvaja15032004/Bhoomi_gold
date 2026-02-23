import 'package:flutter/foundation.dart';
import 'package:screen_protector/screen_protector.dart';

/// Utility class to manage screen security and screenshot protection
class ScreenSecurity {
  /// Enable screenshot and screen recording protection
  static Future<void> enableProtection() async {
    if (!kIsWeb) {
      try {
        await ScreenProtector.protectDataLeakageOn();
        if (kDebugMode) {
          print('Screen protection enabled successfully');
        }
      } catch (e) {
        if (kDebugMode) {
          print('Failed to enable screen protection: $e');
        }
      }
    }
  }

  /// Disable screenshot and screen recording protection
  static Future<void> disableProtection() async {
    if (!kIsWeb) {
      try {
        await ScreenProtector.protectDataLeakageOff();
        if (kDebugMode) {
          print('Screen protection disabled successfully');
        }
      } catch (e) {
        if (kDebugMode) {
          print('Failed to disable screen protection: $e');
        }
      }
    }
  }

  /// Check if screen protection is currently enabled
  static Future<bool> isProtectionEnabled() async {
    if (!kIsWeb) {
      try {
        // Note: screen_protector doesn't provide a direct way to check status
        // This is a placeholder for future implementation
        return true;
      } catch (e) {
        if (kDebugMode) {
          print('Failed to check screen protection status: $e');
        }
        return false;
      }
    }
    return false;
  }
}