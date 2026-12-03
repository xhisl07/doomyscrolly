// Shield Dashboard Screen - Exact implementation from Stitch design
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:haptic_feedback/haptic_feedback.dart';
import '../theme/app_theme.dart';
import '../widgets/breathing_ring.dart';

class ShieldScreen extends StatefulWidget {
  final bool isShieldActive;
  final ValueChanged<bool>? onShieldToggle;
  final double snoozeValue;
  final ValueChanged<double>? onSnoozeChanged;
  final VoidCallback? onTestShield;

  const ShieldScreen({
    super.key,
    this.isShieldActive = true,
    this.onShieldToggle,
    this.snoozeValue = 5,
    this.onSnoozeChanged,
    this.onTestShield,
  });

  @override
  State<ShieldScreen> createState() => _ShieldScreenState();
}

class _ShieldScreenState extends State<ShieldScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _auraController;

  @override
  void initState() {
    super.initState();
    _auraController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _auraController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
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
                  _buildBreathingGlowHero(),
                  const SizedBox(height: 24), // gap-space-lg
                  _buildMicroStatsBento(),
                  const SizedBox(height: 24), // gap-space-lg
                  _buildActiveBlockingHighlights(context),
                  const SizedBox(height: 24), // gap-space-lg
                  _buildGroundingAnchor(context),
                  const SizedBox(height: 24), // gap-space-lg
                  _buildMindfulQuote(context),
                  const SizedBox(height: 16), // pt-space-xs
                  _buildTestShieldButton(context),
                  const SizedBox(height: 16),
                ]),
              ),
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
                  Icons.shield_outlined,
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
                    'Shield',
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

  Widget _buildBreathingGlowHero() {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      padding: const EdgeInsets.all(24), // p-space-lg
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppBorderRadius.lg),
        color: AppColors.surfaceContainerLow,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Ambient radial aura centered behind the ring
          if (widget.isShieldActive)
            Positioned.fill(
              child: Center(
                child: AnimatedBuilder(
                  animation: _auraController,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: 0.9 + _auraController.value * 0.15,
                      child: Container(
                        width: 240,
                        height: 240,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primary.withValues(alpha: 0.08),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

          // Secondary aura
          Positioned(
            top: -48,
            right: -48,
            child: Container(
              width: 144,
              height: 144,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.secondaryContainer.withValues(alpha: 0.15),
              ),
            ),
          ),

          // Content
          Column(
            children: [
              // Status pill badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppBorderRadius.full),
                  color: AppColors.surfaceContainerHigh.withValues(alpha: 0.8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: widget.isShieldActive ? AppColors.primary : AppColors.outline,
                      ),
                    ).animate(onPlay: (controller) => widget.isShieldActive ? controller.repeat() : controller.stop())
                        .scale(
                          begin: const Offset(0.8, 0.8),
                          end: const Offset(1.2, 1.2),
                          duration: 1000.ms,
                          curve: Curves.easeInOut,
                        ),
                    const SizedBox(width: 8),
                    Text(
                      widget.isShieldActive ? 'Active Guard' : 'Shield Paused',
                      style: AppTextStyles.labelSm.copyWith(
                        color: widget.isShieldActive ? AppColors.primary : AppColors.onSurfaceVariant,
                        letterSpacing: 0.04,
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 200.ms).slideY(begin: -0.1),

              const SizedBox(height: 24), // my-space-xs

              // Central Breath Ring & Tactile Shield Core
              BreathingRing(
                size: 192,
                strokeWidth: 7,
                progress: widget.isShieldActive ? 0.85 : 0.0,
                trackColor: AppColors.surfaceContainerHighest,
                progressColor: AppColors.primary,
                glowColor: AppColors.primary,
                animate: widget.isShieldActive,
                centerChild: GestureDetector(
                  onTap: () {
                    Haptics.vibrate(HapticsType.medium);
                    widget.onShieldToggle?.call(!widget.isShieldActive);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 128, // w-32 = 128px
                    height: 128, // h-32 = 128px
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          AppColors.surfaceContainerHighest,
                          AppColors.surfaceContainerLow,
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.8),
                          blurRadius: 28,
                          offset: const Offset(0, 12),
                        ),
                        BoxShadow(
                          color: Colors.white.withValues(alpha: 0.15),
                          blurRadius: 1,
                          offset: const Offset(0, -1),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 56, // w-14 = 56px
                          height: 56, // h-14 = 56px
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.primary.withValues(alpha: 0.15),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withValues(alpha: 0.3),
                                blurRadius: 24,
                                offset: const Offset(0, 0),
                              ),
                            ],
                          ),
                          child: Icon(
                            widget.isShieldActive ? Icons.shield : Icons.shield_outlined,
                            size: 32,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.isShieldActive ? 'Protected' : 'Paused',
                          style: AppTextStyles.labelMd,
                        ),
                        Text(
                          widget.isShieldActive ? 'Tap to Pause' : 'Tap to Resume',
                          style: AppTextStyles.labelSm.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24), // mt-space-md

              // Headline
              Column(
                children: [
                  Text(
                    widget.isShieldActive
                        ? 'Doomscroll Shield Active'
                        : 'Shield Paused for Breathing',
                    style: AppTextStyles.headlineSm,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.isShieldActive
                        ? 'Savoring unhurried digital quietude'
                        : 'Enjoy your mindful breathing space',
                    style: AppTextStyles.bodySm.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMicroStatsBento() {
    return Row(
      children: [
        Expanded(
          child: _StatTile(
            icon: Icons.hourglass_empty,
            iconColor: AppColors.primary,
            value: '1h 42m',
            label: 'Reclaimed',
          ),
        ),
        const SizedBox(width: 8), // gap-space-xs
        Expanded(
          child: _StatTile(
            icon: Icons.pan_tool,
            iconColor: AppColors.secondary,
            value: '14',
            label: 'Frictions',
          ),
        ),
        const SizedBox(width: 8), // gap-space-xs
        Expanded(
          child: _StatTile(
            icon: Icons.spa,
            iconColor: AppColors.tertiary,
            value: '94%',
            label: 'Zen Score',
            valueColor: AppColors.primary,
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;
  final Color? valueColor;

  const _StatTile({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16), // p-space-sm
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppBorderRadius.DEFAULT),
        color: AppColors.surfaceContainerLow,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 28, // w-7 = 28px
            height: 28, // h-7 = 28px
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.surfaceContainer,
            ),
            child: Center(
              child: Icon(
                icon,
                size: 16,
                color: iconColor,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: AppTextStyles.headlineSm.copyWith(
              color: valueColor ?? AppColors.onSurface,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppTextStyles.labelSm.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.1);
  }
}

Widget _buildActiveBlockingHighlights(BuildContext context) {
  return Container(
    padding: const EdgeInsets.all(20), // p-space-md
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(AppBorderRadius.lg),
      color: AppColors.surfaceContainerLow,
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.1),
          blurRadius: 4,
          offset: const Offset(0, 1),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Row(
          children: [
            Icon(
              Icons.verified_user,
              size: 18,
              color: AppColors.onSurfaceVariant,
            ),
            const SizedBox(width: 8),
            Text(
              'Target Feeds',
              style: AppTextStyles.labelLg,
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppBorderRadius.full),
                color: AppColors.primary.withValues(alpha: 0.1),
              ),
              child: Text(
                'Intentionally Locked',
                style: AppTextStyles.labelSm.copyWith(
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // App filter chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _ActiveChip(
                label: 'Instagram',
                subtitle: 'Feed & Reels',
                isActive: true,
                dotColor: AppColors.primary,
              ),
              const SizedBox(width: 8),
              _ActiveChip(
                label: 'YouTube',
                subtitle: 'Shorts',
                isActive: true,
                dotColor: AppColors.primary,
              ),
              const SizedBox(width: 8),
              _ActiveChip(
                label: 'TikTok',
                subtitle: '',
                isActive: false,
                dotColor: AppColors.outline,
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Snooze slider
        _SnoozeSlider(),
      ],
    ),
  );
}

class _ActiveChip extends StatelessWidget {
  final String label;
  final String subtitle;
  final bool isActive;
  final Color dotColor;

  const _ActiveChip({
    required this.label,
    required this.subtitle,
    required this.isActive,
    required this.dotColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppBorderRadius.full),
        color: isActive
            ? AppColors.surfaceContainerHigh
            : AppColors.surfaceContainer,
        boxShadow: isActive
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ]
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: dotColor,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: AppTextStyles.labelMd,
          ),
          if (subtitle.isNotEmpty) ...[
            const SizedBox(width: 6),
            Text(
              subtitle,
              style: AppTextStyles.labelSm.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SnoozeSlider extends StatefulWidget {
  @override
  State<_SnoozeSlider> createState() => _SnoozeSliderState();
}

class _SnoozeSliderState extends State<_SnoozeSlider> {
  double _value = 5;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16), // p-space-sm
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppBorderRadius.DEFAULT),
        color: AppColors.surfaceContainer,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(
                      Icons.timer,
                      size: 16,
                      color: AppColors.secondary,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'Temporary Breathing Space',
                        style: AppTextStyles.labelMd,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _value == 0 ? 'Always Guarded (0m)' : 'Quick ${_value.toInt()}m Pause',
                style: AppTextStyles.labelMd.copyWith(color: AppColors.secondary),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Custom slider
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 2,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
              activeTrackColor: AppColors.primary,
              inactiveTrackColor: AppColors.surfaceContainerHighest,
              thumbColor: AppColors.primary,
              overlayColor: AppColors.primary.withValues(alpha: 0.15),
            ),
            child: Slider(
              value: _value,
              min: 0,
              max: 30,
              divisions: 6,
              label: _value == 0 ? 'Continuous Shield' : '${_value.toInt()}m',
              onChanged: (v) {
                setState(() => _value = v);
                Haptics.vibrate(HapticsType.light);
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Continuous Shield', style: AppTextStyles.labelSm.copyWith(color: AppColors.onSurfaceVariant, fontSize: 11)),
                Text('15m', style: AppTextStyles.labelSm.copyWith(color: AppColors.onSurfaceVariant, fontSize: 11)),
                Text('30m Sabbatical', style: AppTextStyles.labelSm.copyWith(color: AppColors.onSurfaceVariant, fontSize: 11)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Widget _buildGroundingAnchor(BuildContext context) {
  return Container(
    height: 128, // h-32 = 128px
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(AppBorderRadius.lg),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.2),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: Stack(
      children: [
        // Background image placeholder
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppBorderRadius.lg),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.surfaceContainerHigh,
                AppColors.surfaceContainerLow,
              ],
            ),
          ),
          child: Center(
            child: Icon(
              Icons.nature_people,
              size: 64,
              color: AppColors.primary.withValues(alpha: 0.3),
            ),
          ),
        ),

        // Gradient overlay
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppBorderRadius.lg),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  AppColors.surfaceContainerLow.withValues(alpha: 0.4),
                  AppColors.surfaceContainerLow,
                ],
                stops: const [0.0, 0.6, 1.0],
              ),
            ),
          ),
        ),

        // Content
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Padding(
            padding: const EdgeInsets.all(20), // p-space-md
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Grounding Anchor',
                        style: AppTextStyles.labelSm.copyWith(
                          color: AppColors.primary,
                          letterSpacing: 0.12,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Gentle breath resets dopamine',
                        style: AppTextStyles.headlineSm,
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 32, // w-8 = 32px
                  height: 32, // h-8 = 32px
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.surfaceContainerHigh.withValues(alpha: 0.8),
                  ),
                  child: Center(
                    child: Icon(
                      Icons.self_improvement,
                      size: 18,
                      color: AppColors.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.1);
}

Widget _buildMindfulQuote(BuildContext context) {
  return Container(
    clipBehavior: Clip.antiAlias,
    padding: const EdgeInsets.all(20), // p-space-md
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(AppBorderRadius.lg),
      color: AppColors.surfaceContainerHigh,
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.3),
          blurRadius: 16,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: Stack(
      children: [
        // Subtle glow accent
        Positioned(
          top: -40,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              width: 180,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withValues(alpha: 0.15),
              ),
            ),
          ),
        ),

        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36, // w-9 = 36px
              height: 36, // h-9 = 36px
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withValues(alpha: 0.1),
              ),
              child: Center(
                child: Icon(
                  Icons.air,
                  size: 20,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(width: 12), // gap-space-sm
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Mindful Insight of the Hour',
                    style: AppTextStyles.labelSm.copyWith(
                      color: AppColors.primary,
                      letterSpacing: 0.08,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '"Notice the quiet urge to scroll. Breathe deeply into the chest for 4 seconds, exhale calm into the hands."',
                    style: AppTextStyles.bodyMd.copyWith(
                      fontStyle: FontStyle.italic,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 16), // mt-space-sm
                  Row(
                    children: [
                      Container(
                        height: 40,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(AppBorderRadius.full),
                          color: AppColors.surfaceContainerHigh,
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () => Haptics.vibrate(HapticsType.medium),
                            borderRadius: BorderRadius.circular(AppBorderRadius.full),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.play_circle,
                                    size: 16,
                                    color: AppColors.secondary,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Start 16-sec box breath',
                                    style: AppTextStyles.labelMd.copyWith(
                                      color: AppColors.secondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    ),
  ).animate().fadeIn(delay: 700.ms).slideY(begin: 0.1);
}

Widget _buildTestShieldButton(BuildContext context) {
  return Center(
    child: Container(
      width: double.infinity,
      height: 56, // h-14 = 56px
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppBorderRadius.full),
        color: AppColors.surfaceContainerHigh,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => Haptics.vibrate(HapticsType.medium),
          borderRadius: BorderRadius.circular(AppBorderRadius.full),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 24, // w-6 = 24px
                height: 24, // h-6 = 24px
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primaryContainer.withValues(alpha: 0.2),
                ),
                child: Center(
                  child: Icon(
                    Icons.visibility,
                    size: 16,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 12), // gap-space-sm
              Text(
                'Test Intervention Intercept',
                style: AppTextStyles.labelLg,
              ),
              const SizedBox(width: 12), // gap-space-sm
              Icon(
                Icons.chevron_right,
                size: 18,
                color: AppColors.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(delay: 800.ms).slideY(begin: 0.1),
  );
}