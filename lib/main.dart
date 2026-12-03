import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:haptic_feedback/haptic_feedback.dart';
import 'src/providers/app_provider.dart';
import 'src/services/storage_service.dart';
import 'src/screens/shield_screen.dart';
import 'src/screens/blocked_apps_screen.dart';
import 'src/screens/permissions_screen.dart';
import 'src/theme/app_theme.dart';
import 'src/widgets/permission_card.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize storage
  await StorageService.init();

  runApp(const DoomscrollBlockerApp());
}

class DoomscrollBlockerApp extends StatelessWidget {
  const DoomscrollBlockerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppProvider()),
      ],
      child: MaterialApp(
        title: 'ZenScroll',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.dark, // Default to dark for the Serene Tactile design
        home: const MainNavigationScreen(),
      ),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  int _currentIndex = 0;
  late AnimationController _navController;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _navController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppProvider>().initialize();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      context.read<AppProvider>().refreshStatus();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _navController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        // Build permissions list for the setup screen
        final permissions = [
          PermissionItem(
            title: 'Accessibility',
            description: 'Detects Instagram Reels, Explore feed, and YouTube launches to trigger mindful pauses.',
            icon: Icons.accessibility_new,
            iconColor: AppColors.primary,
            backgroundColor: AppColors.primaryContainer.withValues(alpha: 0.2),
            isGranted: provider.status.accessibilityEnabled,
            featureLabel: 'Reels • For You • YouTube Kill',
            featureColor: AppColors.primary,
            onTap: () => provider.openAccessibilitySettings(),
          ),
          PermissionItem(
            title: 'Display Over Apps',
            description: 'Draws smooth black overlays on addictive content sections while preserving Stories.',
            icon: Icons.layers_outlined,
            iconColor: AppColors.secondary,
            backgroundColor: AppColors.secondaryContainer.withValues(alpha: 0.3),
            isGranted: provider.status.overlayEnabled,
            featureLabel: 'Overlay Blocks',
            featureColor: AppColors.secondary,
            onTap: () => provider.openOverlaySettings(),
          ),
          PermissionItem(
            title: 'Usage Stats',
            description: 'Monitors app launches to instantly terminate YouTube before any content loads.',
            icon: Icons.analytics_outlined,
            iconColor: AppColors.tertiary,
            backgroundColor: AppColors.tertiaryContainer.withValues(alpha: 0.2),
            isGranted: provider.status.usageStatsEnabled,
            featureLabel: 'Instant App Kill',
            featureColor: AppColors.tertiary,
            onTap: () => provider.openUsageStatsSettings(),
          ),
          PermissionItem(
            title: 'Notifications',
            description: 'Shows gentle alerts when shields intercept content. No marketing, only mindful nudges.',
            icon: Icons.notifications_outlined,
            iconColor: AppColors.tertiary,
            backgroundColor: AppColors.tertiaryContainer.withValues(alpha: 0.2),
            isGranted: provider.status.notificationsEnabled,
            featureLabel: 'Mindful Alerts',
            featureColor: AppColors.tertiary,
            onTap: () => provider.openNotificationSettings(),
          ),
        ];

        final screens = [
          ShieldScreen(
            isShieldActive: provider.status.serviceEnabled,
            onShieldToggle: (value) async {
              if (value) {
                await provider.enableService();
              } else {
                await provider.disableService();
              }
              if (context.mounted) Haptics.vibrate(HapticsType.medium);
            },
            snoozeValue: 5,
            onSnoozeChanged: (v) => Haptics.vibrate(HapticsType.light),
            onTestShield: () => Haptics.vibrate(HapticsType.heavy),
          ),
          BlockedAppsScreen(
            instagramProtected: provider.status.settings.blockReels,
            youtubeProtected: provider.status.settings.blockYouTube,
            onInstagramToggle: provider.toggleBlockReels,
            onYoutubeToggle: provider.toggleBlockYouTube,
            onInstagramCustomize: () => Haptics.vibrate(HapticsType.medium),
            onYoutubeCustomize: () => Haptics.vibrate(HapticsType.medium),
            globalFrictionLevel: 2,
            onGlobalFrictionChanged: (v) => Haptics.vibrate(HapticsType.medium),
            onAddMoreApps: () => Haptics.vibrate(HapticsType.medium),
            onTestIntervention: () => Haptics.vibrate(HapticsType.heavy),
          ),
          PermissionsScreen(
            permissions: permissions,
            onVerifyAll: () async {
              // Refresh status after verification
              await provider.refreshStatus();
            },
            onOpenAccessibilitySettings: provider.openAccessibilitySettings,
            onOpenOverlaySettings: provider.openOverlaySettings,
            onOpenUsageStatsSettings: provider.openUsageStatsSettings,
            onOpenNotificationSettings: provider.openNotificationSettings,
            onRunDiagnostics: () => Haptics.vibrate(HapticsType.medium),
          ),
        ];

        return Scaffold(
          extendBody: true,
          body: IndexedStack(
            index: _currentIndex,
            children: screens,
          ),
          bottomNavigationBar: SafeArea(
            child: Center(
              heightFactor: 1.0,
              child: Container(
                constraints: const BoxConstraints(maxWidth: 360),
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppBorderRadius.full),
                  color: AppColors.surfaceContainerHigh.withValues(alpha: 0.94),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.6),
                      blurRadius: 36,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _NavItem(
                      icon: Icons.shield_outlined,
                      activeIcon: Icons.shield,
                      label: 'Shield',
                      index: 0,
                      isActive: _currentIndex == 0,
                      onTap: () => _onNavTap(0),
                    ),
                    _NavItem(
                      icon: Icons.block_outlined,
                      activeIcon: Icons.block,
                      label: 'Apps',
                      index: 1,
                      isActive: _currentIndex == 1,
                      onTap: () => _onNavTap(1),
                    ),
                    _NavItem(
                      icon: Icons.tune_outlined,
                      activeIcon: Icons.tune,
                      label: 'Setup',
                      index: 2,
                      isActive: _currentIndex == 2,
                      onTap: () => _onNavTap(2),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _onNavTap(int index) {
    if (index == _currentIndex) return;
    setState(() {
      _currentIndex = index;
    });
    _navController.forward(from: 0);
    Haptics.vibrate(HapticsType.light);
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final int index;
  final bool isActive;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.index,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppBorderRadius.full),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppBorderRadius.full),
              color: isActive
                  ? AppColors.primaryContainer.withValues(alpha: 0.2)
                  : Colors.transparent,
              boxShadow: isActive
                  ? [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.18),
                        blurRadius: 16,
                        offset: const Offset(0, 0),
                      ),
                    ]
                  : null,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isActive ? activeIcon : icon,
                  size: 22,
                  color: isActive
                      ? AppColors.primary
                      : AppColors.onSurfaceVariant,
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: AppTextStyles.labelSm.copyWith(
                    color: isActive
                        ? AppColors.primary
                        : AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}