// Platform channel service for communicating with native Android code
import 'package:flutter/services.dart';
import '../models/block_settings.dart';
import '../models/service_status.dart';

class PlatformChannelService {
  static const MethodChannel _channel = MethodChannel('com.doomscroll.blocker/control');

  // Get current service status
  static Future<ServiceStatus> getStatus() async {
    try {
      final Map<dynamic, dynamic> result = await _channel.invokeMethod('getStatus');
      return ServiceStatus.fromMap(Map<String, dynamic>.from(result));
    } on PlatformException catch (e) {
      throw PlatformChannelException('Failed to get status: ${e.message}');
    }
  }

  // Enable the blocking service
  static Future<void> enableService(BlockSettings settings) async {
    try {
      await _channel.invokeMethod('enableService', settings.toMap());
    } on PlatformException catch (e) {
      throw PlatformChannelException('Failed to enable service: ${e.message}');
    }
  }

  // Disable the blocking service
  static Future<void> disableService() async {
    try {
      await _channel.invokeMethod('disableService');
    } on PlatformException catch (e) {
      throw PlatformChannelException('Failed to disable service: ${e.message}');
    }
  }

  // Update blocking settings
  static Future<void> updateSettings(BlockSettings settings) async {
    try {
      await _channel.invokeMethod('updateSettings', settings.toMap());
    } on PlatformException catch (e) {
      throw PlatformChannelException('Failed to update settings: ${e.message}');
    }
  }

  // Open accessibility settings
  static Future<void> openAccessibilitySettings() async {
    try {
      await _channel.invokeMethod('openAccessibilitySettings');
    } on PlatformException catch (e) {
      throw PlatformChannelException('Failed to open accessibility settings: ${e.message}');
    }
  }

  // Open overlay permission settings
  static Future<void> openOverlaySettings() async {
    try {
      await _channel.invokeMethod('openOverlaySettings');
    } on PlatformException catch (e) {
      throw PlatformChannelException('Failed to open overlay settings: ${e.message}');
    }
  }

  // Open usage stats settings
  static Future<void> openUsageStatsSettings() async {
    try {
      await _channel.invokeMethod('openUsageStatsSettings');
    } on PlatformException catch (e) {
      throw PlatformChannelException('Failed to open usage stats settings: ${e.message}');
    }
  }

  // Check if accessibility service is enabled
  static Future<bool> isAccessibilityEnabled() async {
    try {
      return await _channel.invokeMethod('isAccessibilityEnabled');
    } on PlatformException catch (e) {
      throw PlatformChannelException('Failed to check accessibility: ${e.message}');
    }
  }

  // Check if overlay permission is granted
  static Future<bool> isOverlayEnabled() async {
    try {
      return await _channel.invokeMethod('isOverlayEnabled');
    } on PlatformException catch (e) {
      throw PlatformChannelException('Failed to check overlay: ${e.message}');
    }
  }

  // Check if usage stats permission is granted
  static Future<bool> isUsageStatsEnabled() async {
    try {
      return await _channel.invokeMethod('isUsageStatsEnabled');
    } on PlatformException catch (e) {
      throw PlatformChannelException('Failed to check usage stats: ${e.message}');
    }
  }

  // Open notification settings
  static Future<void> openNotificationSettings() async {
    try {
      await _channel.invokeMethod('openNotificationSettings');
    } on PlatformException catch (e) {
      throw PlatformChannelException('Failed to open notification settings: ${e.message}');
    }
  }

  // Check if notification permission is granted
  static Future<bool> isNotificationEnabled() async {
    try {
      return await _channel.invokeMethod('isNotificationEnabled');
    } on PlatformException catch (e) {
      throw PlatformChannelException('Failed to check notifications: ${e.message}');
    }
  }
}

// Custom exception for platform channel errors
class PlatformChannelException implements Exception {
  final String message;
  const PlatformChannelException(this.message);

  @override
  String toString() => 'PlatformChannelException: $message';
}