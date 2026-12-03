// Storage service for persisting app settings locally
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/block_settings.dart';

class StorageService {
  static const String _keyServiceEnabled = 'service_enabled';
  static const String _keyBlockSettings = 'block_settings';
  static const String _keyOnboardingComplete = 'onboarding_complete';
  static const String _keyFirstLaunch = 'first_launch';
  static const String _keyMigratedReelDefault = 'migrated_reel_default_v3';

  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static SharedPreferences get _instance {
    if (_prefs == null) {
      throw StateError('StorageService not initialized. Call init() first.');
    }
    return _prefs!;
  }

  // Service enabled state
  static Future<bool> getServiceEnabled() async {
    return _instance.getBool(_keyServiceEnabled) ?? false;
  }

  static Future<void> setServiceEnabled(bool enabled) async {
    await _instance.setBool(_keyServiceEnabled, enabled);
  }

  // Block settings
  static Future<BlockSettings> getBlockSettings() async {
    final String? jsonString = _instance.getString(_keyBlockSettings);
    if (jsonString != null && jsonString.isNotEmpty) {
      try {
        final Map<String, dynamic> map = Map<String, dynamic>.from(jsonDecode(jsonString));
        var settings = BlockSettings.fromMap(map);
        if (!(_instance.getBool(_keyMigratedReelDefault) ?? false)) {
          await _instance.setBool(_keyMigratedReelDefault, true);
          if (settings.maxReelsBeforeBlock == 10) {
            settings = settings.copyWith(maxReelsBeforeBlock: 0);
            await setBlockSettings(settings);
          }
        }
        return settings;
      } catch (_) {
        return const BlockSettings();
      }
    }
    await _instance.setBool(_keyMigratedReelDefault, true);
    return const BlockSettings();
  }

  static Future<void> setBlockSettings(BlockSettings settings) async {
    await _instance.setString(_keyBlockSettings, jsonEncode(settings.toMap()));
  }

  // Onboarding
  static Future<bool> isOnboardingComplete() async {
    return _instance.getBool(_keyOnboardingComplete) ?? false;
  }

  static Future<void> setOnboardingComplete(bool complete) async {
    await _instance.setBool(_keyOnboardingComplete, complete);
  }

  // First launch
  static Future<bool> isFirstLaunch() async {
    return _instance.getBool(_keyFirstLaunch) ?? true;
  }

  static Future<void> setFirstLaunch(bool firstLaunch) async {
    await _instance.setBool(_keyFirstLaunch, firstLaunch);
  }

  // Clear all data (for testing/reset)
  static Future<void> clearAll() async {
    await _instance.clear();
  }
}