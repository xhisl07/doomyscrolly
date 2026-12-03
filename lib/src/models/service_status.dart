// Service status model for the app
import 'block_settings.dart';

class ServiceStatus {
  final bool serviceEnabled;
  final BlockSettings settings;
  final bool accessibilityEnabled;
  final bool overlayEnabled;
  final bool usageStatsEnabled;
  final bool notificationsEnabled;

  const ServiceStatus({
    this.serviceEnabled = false,
    this.settings = const BlockSettings(),
    this.accessibilityEnabled = false,
    this.overlayEnabled = false,
    this.usageStatsEnabled = false,
    this.notificationsEnabled = false,
  });

  ServiceStatus copyWith({
    bool? serviceEnabled,
    BlockSettings? settings,
    bool? accessibilityEnabled,
    bool? overlayEnabled,
    bool? usageStatsEnabled,
    bool? notificationsEnabled,
  }) {
    return ServiceStatus(
      serviceEnabled: serviceEnabled ?? this.serviceEnabled,
      settings: settings ?? this.settings,
      accessibilityEnabled: accessibilityEnabled ?? this.accessibilityEnabled,
      overlayEnabled: overlayEnabled ?? this.overlayEnabled,
      usageStatsEnabled: usageStatsEnabled ?? this.usageStatsEnabled,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'serviceEnabled': serviceEnabled,
      'settings': settings.toMap(),
      'accessibilityEnabled': accessibilityEnabled,
      'overlayEnabled': overlayEnabled,
      'usageStatsEnabled': usageStatsEnabled,
      'notificationsEnabled': notificationsEnabled,
    };
  }

  factory ServiceStatus.fromMap(Map<String, dynamic> map) {
    final rawSettings = map['settings'];
    final Map<String, dynamic> settingsMap = rawSettings is Map
        ? Map<String, dynamic>.from(rawSettings)
        : map;
    return ServiceStatus(
      serviceEnabled: map['serviceEnabled'] ?? false,
      settings: BlockSettings.fromMap(settingsMap),
      accessibilityEnabled: map['accessibilityEnabled'] ?? false,
      overlayEnabled: map['overlayEnabled'] ?? false,
      usageStatsEnabled: map['usageStatsEnabled'] ?? false,
      notificationsEnabled: map['notificationsEnabled'] ?? false,
    );
  }

  bool get allPermissionsGranted =>
      accessibilityEnabled && overlayEnabled && usageStatsEnabled && notificationsEnabled;

  @override
  String toString() {
    return 'ServiceStatus(enabled: $serviceEnabled, a11y: $accessibilityEnabled, overlay: $overlayEnabled, usage: $usageStatsEnabled, notifications: $notificationsEnabled, settings: $settings)';
  }
}