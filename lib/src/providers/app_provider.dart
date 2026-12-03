// Main app provider for state management
import 'package:flutter/foundation.dart';
import '../models/block_settings.dart';
import '../models/service_status.dart';
import '../services/platform_channel_service.dart';
import '../services/storage_service.dart';

class AppProvider extends ChangeNotifier {
  ServiceStatus _status = const ServiceStatus();
  bool _isLoading = false;
  String? _error;

  ServiceStatus get status => _status;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isServiceActive => _status.serviceEnabled && _status.allPermissionsGranted;

  // Initialize the app state
  Future<void> initialize() async {
    _setLoading(true);
    try {
      // Load local settings first
      final localEnabled = await StorageService.getServiceEnabled();
      final localSettings = await StorageService.getBlockSettings();

      _status = _status.copyWith(
        serviceEnabled: localEnabled,
        settings: localSettings,
      );

      // Sync persisted Flutter settings to native preferences without starting services
      await PlatformChannelService.updateSettings(localSettings);

      // Then sync full status and permission flags from platform
      await refreshStatus();
    } catch (e) {
      _setError('Failed to initialize: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Refresh status from platform
  Future<void> refreshStatus() async {
    try {
      final platformStatus = await PlatformChannelService.getStatus();
      _status = platformStatus;
      notifyListeners();
    } catch (e) {
      _setError('Failed to refresh status: $e');
    }
  }

  // Enable the blocking service
  Future<bool> enableService() async {
    _setLoading(true);
    _clearError();
    try {
      await PlatformChannelService.enableService(_status.settings);
      await StorageService.setServiceEnabled(true);

      _status = _status.copyWith(serviceEnabled: true);
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Failed to enable service: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Disable the blocking service
  Future<bool> disableService() async {
    _setLoading(true);
    _clearError();
    try {
      await PlatformChannelService.disableService();
      await StorageService.setServiceEnabled(false);

      _status = _status.copyWith(serviceEnabled: false);
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Failed to disable service: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Update block settings
  Future<bool> updateSettings(BlockSettings newSettings) async {
    _setLoading(true);
    _clearError();
    try {
      await PlatformChannelService.updateSettings(newSettings);
      await StorageService.setBlockSettings(newSettings);

      _status = _status.copyWith(settings: newSettings);
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Failed to update settings: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Toggle individual settings
  Future<void> toggleBlockReels(bool value) async {
    await updateSettings(_status.settings.copyWith(blockReels: value));
  }

  Future<void> toggleBlockForYou(bool value) async {
    await updateSettings(_status.settings.copyWith(blockForYou: value));
  }

  Future<void> toggleBlockChatReels(bool value) async {
    await updateSettings(_status.settings.copyWith(blockChatReels: value));
  }

  Future<void> toggleBlockYouTube(bool value) async {
    await updateSettings(_status.settings.copyWith(blockYouTube: value));
  }

  Future<void> updateMaxReelsBeforeBlock(int value) async {
    await updateSettings(_status.settings.copyWith(maxReelsBeforeBlock: value));
  }

  // Open system settings
  Future<void> openAccessibilitySettings() async {
    try {
      await PlatformChannelService.openAccessibilitySettings();
    } catch (e) {
      _setError('Failed to open accessibility settings: $e');
    }
  }

  Future<void> openOverlaySettings() async {
    try {
      await PlatformChannelService.openOverlaySettings();
    } catch (e) {
      _setError('Failed to open overlay settings: $e');
    }
  }

  Future<void> openUsageStatsSettings() async {
    try {
      await PlatformChannelService.openUsageStatsSettings();
    } catch (e) {
      _setError('Failed to open usage stats settings: $e');
    }
  }

  Future<void> openNotificationSettings() async {
    try {
      await PlatformChannelService.openNotificationSettings();
    } catch (e) {
      _setError('Failed to open notification settings: $e');
    }
  }

  // Check individual permissions
  Future<void> checkPermissions() async {
    try {
      final a11y = await PlatformChannelService.isAccessibilityEnabled();
      final overlay = await PlatformChannelService.isOverlayEnabled();
      final usage = await PlatformChannelService.isUsageStatsEnabled();
      final notifications = await PlatformChannelService.isNotificationEnabled();

      _status = _status.copyWith(
        accessibilityEnabled: a11y,
        overlayEnabled: overlay,
        usageStatsEnabled: usage,
        notificationsEnabled: notifications,
      );
      notifyListeners();
    } catch (e) {
      _setError('Failed to check permissions: $e');
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
    notifyListeners();
  }

  void clearError() {
    _clearError();
  }
}