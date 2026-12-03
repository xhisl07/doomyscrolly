// Blocked Apps Screen - Exact implementation from Stitch design
import 'package:flutter/material.dart';
import 'package:haptic_feedback/haptic_feedback.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/tactile_switch.dart';
import '../providers/app_provider.dart';

class BlockedAppsScreen extends StatefulWidget {
  final bool instagramProtected;
  final bool youtubeProtected;
  final ValueChanged<bool>? onInstagramToggle;
  final ValueChanged<bool>? onYoutubeToggle;
  final VoidCallback? onInstagramCustomize;
  final VoidCallback? onYoutubeCustomize;
  final int globalFrictionLevel;
  final ValueChanged<int>? onGlobalFrictionChanged;
  final VoidCallback? onAddMoreApps;
  final VoidCallback? onTestIntervention;

  const BlockedAppsScreen({
    super.key,
    this.instagramProtected = true,
    this.youtubeProtected = true,
    this.onInstagramToggle,
    this.onYoutubeToggle,
    this.onInstagramCustomize,
    this.onYoutubeCustomize,
    this.globalFrictionLevel = 2,
    this.onGlobalFrictionChanged,
    this.onAddMoreApps,
    this.onTestIntervention,
  });

  @override
  State<BlockedAppsScreen> createState() => _BlockedAppsScreenState();
}

class _BlockedAppsScreenState extends State<BlockedAppsScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  int _selectedFilter = 0;
  bool _showBarrierModal = false;
  int _selectedBarrier = 1;
  String _currentAppForModal = '';
  int? _pendingReelLimit;

  final List<String> _filters = ['All', 'Social', 'Video', 'Custom'];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _showBarrierCustomizer(String appName, int currentBarrier) {
    setState(() {
      _currentAppForModal = appName;
      _selectedBarrier = currentBarrier;
      _showBarrierModal = true;
    });
    _controller.forward();
    Haptics.vibrate(HapticsType.medium);
  }

  void _hideBarrierCustomizer() {
    _controller.reverse().then((_) {
      if (!mounted) return;
      setState(() {
        _showBarrierModal = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Stack(
          children: [
            CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                // Header
                SliverToBoxAdapter(
                  child: _buildHeader(),
                ),

                // Content
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.margin,
                    AppSpacing.spaceMd,
                    AppSpacing.margin,
                    110, // Space for floating bottom nav
                  ),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      _buildSearchField(),
                      const SizedBox(height: 16), // gap-space-md
                      _buildFilterChips(),
                      const SizedBox(height: 24), // gap-space-lg

                      // Instagram Card
                      AppProtectionCard(
                        name: 'Instagram',
                        subtitle: 'Reels • Feed • Explore • DM Videos',
                        badgeText: 'ACTIVE',
                        icon: Icon(
                          Icons.photo_camera,
                          size: 24,
                          color: AppColors.onPrimary,
                        ),
                        isProtected: widget.instagramProtected,
                        onProtectionChanged: widget.onInstagramToggle,
                        accentColor: AppColors.instagramGradientEnd,
                        detailItems: [
                          AppDetailGridItem(
                            label: 'Reels',
                            value: 'Blocked',
                            icon: Icons.video_library,
                            iconColor: AppColors.instagramGradientEnd,
                            valueColor: AppColors.error,
                          ),
                          AppDetailGridItem(
                            label: 'Feed',
                            value: 'Overlay',
                            icon: Icons.rss_feed,
                            iconColor: AppColors.instagramGradientMid,
                            valueColor: AppColors.error,
                          ),
                          AppDetailGridItem(
                            label: 'Explore',
                            value: 'Overlay*',
                            icon: Icons.explore,
                            iconColor: AppColors.instagramGradientStart,
                            valueColor: AppColors.error,
                          ),
                          AppDetailGridItem(
                            label: 'DM Videos',
                            value: 'Prevented',
                            icon: Icons.chat_bubble,
                            iconColor: AppColors.primary,
                            valueColor: AppColors.error,
                          ),
                        ],
                        customizationContent: _buildInstagramCustomization(),
                        onCustomizeTap: widget.onInstagramCustomize,
                        semanticLabel: 'Toggle Instagram protection',
                      ),

                      // YouTube Card
                      AppProtectionCard(
                        name: 'YouTube / YouTube Music',
                        subtitle: 'App kill • Shorts intercept',
                        badgeText: 'ACTIVE',
                        icon: Icon(
                          Icons.play_circle,
                          size: 24,
                          color: Colors.white,
                        ),
                        iconGradientColors: const [
                          AppColors.youtubeRedStart,
                          AppColors.youtubeRedEnd,
                        ],
                        isProtected: widget.youtubeProtected,
                        onProtectionChanged: widget.onYoutubeToggle,
                        accentColor: Colors.red,
                        detailItems: [
                          AppDetailGridItem(
                            label: 'App Launch',
                            value: 'Killed',
                            icon: Icons.block,
                            iconColor: Colors.red,
                            valueColor: AppColors.error,
                          ),
                          AppDetailGridItem(
                            label: 'Shorts',
                            value: 'Prevented',
                            icon: Icons.short_text,
                            iconColor: Colors.redAccent,
                            valueColor: AppColors.error,
                          ),
                          AppDetailGridItem(
                            label: 'Music',
                            value: 'Killed',
                            icon: Icons.music_note,
                            iconColor: Colors.red,
                            valueColor: AppColors.error,
                          ),
                        ],
                        customizationContent: _buildYoutubeCustomization(),
                        onCustomizeTap: widget.onYoutubeCustomize,
                        semanticLabel: 'Toggle YouTube protection',
                      ),

                      // Add More Apps Card
                      AddMoreAppsCard(
                        onTap: widget.onAddMoreApps,
                        suggestions: [
                          AppSuggestionPill(
                            label: 'TikTok',
                            dotColor: Colors.black,
                            icon: Icons.music_video,
                          ),
                          AppSuggestionPill(
                            label: 'X (Twitter)',
                            dotColor: Colors.lightBlue,
                            icon: Icons.alternate_email,
                          ),
                          AppSuggestionPill(
                            label: 'Reddit',
                            dotColor: Colors.orange,
                            icon: Icons.forum,
                          ),
                          AppSuggestionPill(
                            label: 'Custom URL',
                            dotColor: AppColors.primary,
                            icon: Icons.link,
                          ),
                        ],
                      ),

                      const SizedBox(height: 16), // gap-space-md

                      // Zen Garden Card
                      ZenGardenCard(
                        streakText: '7-Day Mindful Streak',
                        description: 'Consistent pauses nurture digital wellbeing',
                      ),

                      const SizedBox(height: 16), // gap-space-md

                      // Friction Intensity Card
                      FrictionIntensityCard(
                        value: widget.globalFrictionLevel,
                        onChanged: widget.onGlobalFrictionChanged,
                      ),

                      const SizedBox(height: 16),
                    ]),
                  ),
                ),
              ],
            ),

            // Barrier Customizer Modal
            if (_showBarrierModal)
              BarrierCustomizerModal(
                appName: _currentAppForModal,
                selectedBarrier: _selectedBarrier,
                onBarrierSelected: (v) => setState(() => _selectedBarrier = v),
                onSave: () {
                  _hideBarrierCustomizer();
                  Haptics.vibrate(HapticsType.medium);
                },
                onClose: _hideBarrierCustomizer,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      height: 88,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.margin),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.85),
        border: Border(
          bottom: BorderSide(
            color: Colors.black.withValues(alpha: 0.1),
            width: 1,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // App title
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary.withValues(alpha: 0.2),
                ),
                child: const Icon(
                  Icons.block,
                  size: 18,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ZenScroll',
                    style: AppTextStyles.labelSm.copyWith(
                      color: AppColors.primary,
                      letterSpacing: 0.12,
                    ),
                  ),
                  Text(
                    'Barriers',
                    style: AppTextStyles.headlineSm,
                  ),
                ],
              ),
            ],
          ),

          // Profile avatar
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primary,
            ),
            child: const Center(
              child: Icon(
                Icons.person,
                size: 18,
                color: AppColors.onPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return Container(
      height: 48, // h-12 = 48px
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppBorderRadius.full),
        color: AppColors.surfaceContainerHigh,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: TextField(
        textAlignVertical: TextAlignVertical.center,
        decoration: InputDecoration(
          isDense: true,
          filled: false,
          hintText: 'Search apps or sites to shield…',
          hintStyle: AppTextStyles.bodySm.copyWith(color: AppColors.onSurfaceVariant),
          prefixIcon: Icon(Icons.search, size: 20, color: AppColors.onSurfaceVariant),
          suffixIcon: Icon(Icons.tune, size: 20, color: AppColors.onSurfaceVariant),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        style: AppTextStyles.bodyMd,
      ),
    );
  }

  Widget _buildFilterChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _filters.asMap().entries.map((entry) {
          final index = entry.key;
          final filter = entry.value;
          final isSelected = _selectedFilter == index;

          return Padding(
            padding: EdgeInsets.only(right: index == _filters.length - 1 ? 0 : 8),
            child: AppFilterChip(
              label: filter,
              isSelected: isSelected,
              onTap: () {
                setState(() => _selectedFilter = index);
                Haptics.vibrate(HapticsType.light);
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildInstagramCustomization() {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        final settings = provider.status.settings;
        final reelLimit = _pendingReelLimit ?? settings.maxReelsBeforeBlock;
        return Container(
          padding: const EdgeInsets.only(top: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Toggle switches for specific features
              _buildFeatureToggle(
                'Block Reels Tab',
                'Complete overlay on Reels section',
                settings.blockReels,
                (v) {
                  Haptics.vibrate(HapticsType.light);
                  provider.toggleBlockReels(v);
                },
              ),
              _buildFeatureToggle(
                'Block Feed Auto-play',
                'Static overlay on infinite scroll feed',
                settings.blockForYou,
                (v) {
                  Haptics.vibrate(HapticsType.light);
                  provider.toggleBlockForYou(v);
                },
              ),
              _buildFeatureToggle(
                'Allow Stories on Explore',
                'Stories tray remains visible & playable',
                true,
                (v) => Haptics.vibrate(HapticsType.light),
              ),
              _buildFeatureToggle(
                'Intercept Chat Reels',
                'Prevent reel videos from opening in DMs',
                settings.blockChatReels,
                (v) {
                  Haptics.vibrate(HapticsType.light);
                  provider.toggleBlockChatReels(v);
                },
              ),

              const SizedBox(height: 16),

              // Reel Limit Setting
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppBorderRadius.DEFAULT),
                  color: AppColors.surfaceContainerLow,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.format_list_numbered,
                          size: 18,
                          color: AppColors.secondary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Reel Limit Before Block',
                            style: AppTextStyles.labelMd,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '$reelLimit',
                          style: AppTextStyles.headlineSm.copyWith(color: AppColors.primary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      reelLimit == 0
                          ? 'Block Reels immediately on open'
                          : 'Allow up to $reelLimit reels before showing block overlay',
                      style: AppTextStyles.labelSm.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        trackHeight: 3,
                        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 12),
                        overlayShape: const RoundSliderOverlayShape(overlayRadius: 24),
                        activeTrackColor: AppColors.primary,
                        inactiveTrackColor: AppColors.surfaceContainerHighest,
                        thumbColor: AppColors.primary,
                        overlayColor: AppColors.primary.withValues(alpha: 0.15),
                        valueIndicatorColor: AppColors.primary,
                        valueIndicatorTextStyle: AppTextStyles.labelSm.copyWith(color: AppColors.onPrimary),
                      ),
                      child: Slider(
                        value: reelLimit.toDouble().clamp(0, 50),
                        min: 0,
                        max: 50,
                        divisions: 50,
                        label: reelLimit == 0 ? 'Instant' : '$reelLimit reels',
                        onChanged: (v) {
                          setState(() => _pendingReelLimit = v.round());
                          Haptics.vibrate(HapticsType.light);
                        },
                        onChangeEnd: (v) {
                          final newValue = v.round();
                          setState(() => _pendingReelLimit = null);
                          provider.updateMaxReelsBeforeBlock(newValue);
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              'Instant',
                              style: AppTextStyles.labelSm.copyWith(color: AppColors.onSurfaceVariant, fontSize: 11),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              '25 reels',
                              style: AppTextStyles.labelSm.copyWith(color: AppColors.onSurfaceVariant, fontSize: 11),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              '50 reels',
                              style: AppTextStyles.labelSm.copyWith(color: AppColors.onSurfaceVariant, fontSize: 11),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Per-app barrier selector
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppBorderRadius.DEFAULT),
                  color: AppColors.surfaceContainerLow,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.psychology,
                          size: 18,
                          color: AppColors.secondary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Instagram Friction Profile',
                            style: AppTextStyles.labelMd,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _BarrierRadioOption(
                            title: 'Breath (3s)',
                            isSelected: false,
                            onTap: () => _showBarrierCustomizer('Instagram', 1),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _BarrierRadioOption(
                            title: 'Intent (5s)',
                            isSelected: true,
                            onTap: () => _showBarrierCustomizer('Instagram', 2),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _BarrierRadioOption(
                            title: 'Deep (10s)',
                            isSelected: false,
                            onTap: () => _showBarrierCustomizer('Instagram', 3),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildYoutubeCustomization() {
    return Container(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Toggle switches for specific features
          _buildFeatureToggle(
            'Kill App on Launch',
            'Instantly terminate YouTube process',
            true,
            (v) => Haptics.vibrate(HapticsType.light),
          ),
          _buildFeatureToggle(
            'Block YouTube Music',
            'Extend kill to YouTube Music app',
            true,
            (v) => Haptics.vibrate(HapticsType.light),
          ),
          _buildFeatureToggle(
            'Intercept Shorts Links',
            'Prevent Shorts from opening from external links',
            true,
            (v) => Haptics.vibrate(HapticsType.light),
          ),

          const SizedBox(height: 12),

          // Per-app barrier selector
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppBorderRadius.DEFAULT),
              color: AppColors.surfaceContainerLow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.psychology,
                      size: 18,
                      color: AppColors.secondary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'YouTube Friction Profile',
                        style: AppTextStyles.labelMd,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _BarrierRadioOption(
                        title: 'Breath (3s)',
                        isSelected: false,
                        onTap: () => _showBarrierCustomizer('YouTube', 1),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _BarrierRadioOption(
                        title: 'Intent (5s)',
                        isSelected: false,
                        onTap: () => _showBarrierCustomizer('YouTube', 2),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _BarrierRadioOption(
                        title: 'Zen Master',
                        isSelected: true,
                        onTap: () => _showBarrierCustomizer('YouTube', 4),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureToggle(
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.labelMd),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: AppTextStyles.labelSm.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          TactileSwitch(
            value: value,
            onChanged: onChanged,
            activeTrackColor: AppColors.primary,
            activeThumbColor: AppColors.primary,
          ),
        ],
      ),
    );
  }
}

class _BarrierRadioOption extends StatelessWidget {
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  const _BarrierRadioOption({
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppBorderRadius.full),
          color: isSelected
              ? AppColors.primaryContainer.withValues(alpha: 0.2)
              : AppColors.surfaceContainer,
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.outlineVariant.withValues(alpha: 0.3),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Center(
          child: Text(
            title,
            style: AppTextStyles.labelSm.copyWith(
              color: isSelected ? AppColors.primary : AppColors.onSurfaceVariant,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }
}