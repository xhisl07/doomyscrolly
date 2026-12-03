// App Cards & Filter Chips - Exact implementation from Stitch design
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:haptic_feedback/haptic_feedback.dart';
import '../theme/app_theme.dart';
import 'tactile_switch.dart';

class AppFilterChip extends StatefulWidget {
  final String label;
  final String? count;
  final bool isSelected;
  final VoidCallback? onTap;
  final Widget? leadingIcon;
  final Color? selectedColor;
  final Color? unselectedColor;

  const AppFilterChip({
    super.key,
    required this.label,
    this.count,
    this.isSelected = false,
    this.onTap,
    this.leadingIcon,
    this.selectedColor,
    this.unselectedColor,
  });

  @override
  State<AppFilterChip> createState() => _AppFilterChipState();
}

class _AppFilterChipState extends State<AppFilterChip>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() {
    if (widget.onTap != null) {
      _controller.forward().then((_) => _controller.reverse());
      Haptics.vibrate(HapticsType.light);
      widget.onTap!();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: GestureDetector(
            onTap: _handleTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              height: 36, // h-9 = 36px
              padding: const EdgeInsets.symmetric(horizontal: 16), // px-space-md
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppBorderRadius.full),
                color: widget.isSelected
                    ? (widget.selectedColor ?? AppColors.surfaceContainerHighest)
                    : (widget.unselectedColor ?? AppColors.surfaceContainer),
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
                  if (widget.leadingIcon != null) ...[
                    widget.leadingIcon!,
                    const SizedBox(width: 6),
                  ],
                  Text(
                    widget.label,
                    style: AppTextStyles.labelSm.copyWith(
                      color: widget.isSelected
                          ? AppColors.primary
                          : AppColors.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (widget.count != null) ...[
                    const SizedBox(width: 4),
                    Text(
                      widget.count!,
                      style: AppTextStyles.labelSm.copyWith(
                        color: widget.isSelected
                            ? AppColors.primary
                            : AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// Reusable App Card with expandable customization
class AppProtectionCard extends StatefulWidget {
  final String name;
  final String subtitle;
  final String badgeText;
  final Widget icon;
  final bool isProtected;
  final ValueChanged<bool>? onProtectionChanged;
  final List<Widget> detailItems;
  final Widget? customizationContent;
  final VoidCallback? onCustomizeTap;
  final Color? accentColor;
  final List<Color>? iconGradientColors;
  final String? semanticLabel;

  const AppProtectionCard({
    super.key,
    required this.name,
    required this.subtitle,
    required this.badgeText,
    required this.icon,
    required this.isProtected,
    this.onProtectionChanged,
    this.detailItems = const [],
    this.customizationContent,
    this.onCustomizeTap,
    this.accentColor,
    this.iconGradientColors,
    this.semanticLabel,
  });

  @override
  State<AppProtectionCard> createState() => _AppProtectionCardState();
}

class _AppProtectionCardState extends State<AppProtectionCard>
    with SingleTickerProviderStateMixin {
  bool _isExpanded = false;
  late AnimationController _expandController;
  late Animation<double> _expandAnimation;

  @override
  void initState() {
    super.initState();
    _expandController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _expandAnimation = CurvedAnimation(
      parent: _expandController,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _expandController.dispose();
    super.dispose();
  }

  void _toggleExpanded() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _expandController.forward();
      } else {
        _expandController.reverse();
      }
    });
    Haptics.vibrate(HapticsType.light);
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.accentColor ?? AppColors.primary;

    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppBorderRadius.md),
            color: AppColors.surfaceContainer,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              // Main card content
              Padding(
                padding: const EdgeInsets.all(16), // p-space-md
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // App header with icon, name, badge, and toggle
                    Row(
                      children: [
                        // App icon with gradient background
                        Container(
                          width: 48, // w-12 = 48px
                          height: 48, // h-12 = 48px
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: widget.iconGradientColors ??
                                  const [
                                    AppColors.instagramGradientStart,
                                    AppColors.instagramGradientMid,
                                    AppColors.instagramGradientEnd,
                                  ],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: (widget.iconGradientColors?.last ??
                                        AppColors.instagramGradientEnd)
                                    .withValues(alpha: 0.4),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Center(child: widget.icon),
                        ),
                        const SizedBox(width: 16), // gap-space-md

                        // Name and badge
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      widget.name,
                                      style: AppTextStyles.headlineSm,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(4),
                                      color: AppColors.primaryContainer.withValues(alpha: 0.2),
                                    ),
                                    child: Text(
                                      widget.badgeText,
                                      style: AppTextStyles.labelSm.copyWith(
                                        color: AppColors.primary,
                                        fontSize: 10,
                                        letterSpacing: 0.08,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                widget.subtitle,
                                style: AppTextStyles.bodySm.copyWith(
                                  color: AppColors.onSurfaceVariant,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),

                        // Tactile toggle
                        AppCardTactileToggle(
                          value: widget.isProtected,
                          onChanged: widget.onProtectionChanged,
                          semanticLabel: widget.semanticLabel ?? 'Toggle ${widget.name} protection',
                        ),
                      ],
                    ),

                    // Detail breakdown 2-column bento grid
                    if (widget.detailItems.isNotEmpty) ...[
                      const SizedBox(height: 16), // mt-space-md
                      for (int i = 0; i < widget.detailItems.length; i += 2) ...[
                        Row(
                          children: [
                            Expanded(child: widget.detailItems[i]),
                            const SizedBox(width: 8),
                            if (i + 1 < widget.detailItems.length)
                              Expanded(child: widget.detailItems[i + 1])
                            else
                              const Expanded(child: SizedBox.shrink()),
                          ],
                        ),
                        if (i + 2 < widget.detailItems.length)
                          const SizedBox(height: 8),
                      ],
                    ],

                    // Customize barrier button
                    if (widget.onCustomizeTap != null) ...[
                      const SizedBox(height: 16), // mt-space-md
                      GestureDetector(
                        onTap: () {
                          _toggleExpanded();
                          widget.onCustomizeTap?.call();
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          height: 48, // h-12 = 48px
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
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
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.tune,
                                size: 18,
                                color: accent,
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  'Customize Barrier & Limits',
                                  style: AppTextStyles.labelLg.copyWith(
                                    color: AppColors.onSurface,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              AnimatedRotation(
                                turns: _isExpanded ? 0.5 : 0.0,
                                duration: const Duration(milliseconds: 300),
                                child: Icon(
                                  Icons.keyboard_arrow_down,
                                  size: 20,
                                  color: AppColors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // Expandable customization tray
              if (widget.customizationContent != null)
                AnimatedBuilder(
                  animation: _expandController,
                  builder: (context, child) {
                    return ClipRect(
                      child: Align(
                        heightFactor: _expandAnimation.value,
                        child: child,
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(AppBorderRadius.md),
                      ),
                      color: AppColors.surfaceContainer.withValues(alpha: 0.5),
                    ),
                    child: widget.customizationContent!,
                  ),
                ),
            ],
          ),
        ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.1),

        // Add spacing between cards
        const SizedBox(height: 16), // gap-space-md
      ],
    );
  }
}

// Detail grid item for app cards
class AppDetailGridItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color iconColor;
  final Color? valueColor;
  final String? valueSuffix;

  const AppDetailGridItem({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.iconColor = AppColors.primary,
    this.valueColor,
    this.valueSuffix,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12), // p-space-sm
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppBorderRadius.DEFAULT),
        color: AppColors.surfaceContainerLow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: iconColor),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  style: AppTextStyles.labelSm.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Flexible(
                child: Text(
                  value,
                  style: AppTextStyles.bodyMd.copyWith(
                    color: valueColor ?? AppColors.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (valueSuffix != null) ...[
                const SizedBox(width: 4),
                Text(
                  valueSuffix!,
                  style: AppTextStyles.bodySm.copyWith(
                    color: AppColors.onSurfaceVariant,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

// Add More Apps Card
class AddMoreAppsCard extends StatelessWidget {
  final VoidCallback? onTap;
  final List<Widget> suggestions;
  final String buttonText;

  const AddMoreAppsCard({
    super.key,
    this.onTap,
    this.suggestions = const [],
    this.buttonText = 'Select Apps to Shield',
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      width: double.infinity,
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.all(16), // p-space-md
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppBorderRadius.md),
        color: AppColors.surfaceContainerLow,
        border: Border.all(
          color: AppColors.outlineVariant.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
          children: [
            Container(
              width: 48, // w-12 = 48px
              height: 48, // h-12 = 48px
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.surfaceContainerHigh,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Center(
                child: Icon(
                  Icons.add_moderator,
                  size: 24,
                  color: AppColors.primary,
                ),
              ),
            ).animate().scale(delay: 100.ms, duration: 400.ms, curve: Curves.elasticOut),

            const SizedBox(height: 12), // gap-space-sm

            Text(
              'Protect More Habit Loops',
              style: AppTextStyles.headlineSm,
              textAlign: TextAlign.center,
            ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1),

            const SizedBox(height: 4),

            Text(
              'Quickly safeguard TikTok, X (Twitter), Reddit, or custom URLs',
              style: AppTextStyles.bodySm.copyWith(color: AppColors.onSurfaceVariant),
              textAlign: TextAlign.center,
            ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.1),

            // App suggestion pills
            if (suggestions.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: suggestions.map((s) => s).toList(),
              ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1),
            ],

            const SizedBox(height: 16), // mt-space-xs

            // Primary action button
            Container(
              height: 48, // h-12 = 48px
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppBorderRadius.full),
                color: AppColors.primaryContainer,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    blurRadius: 18,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onTap,
                  borderRadius: BorderRadius.circular(AppBorderRadius.full),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.add, size: 18, color: AppColors.onPrimaryContainer),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            buttonText,
                            style: AppTextStyles.labelLg.copyWith(
                              color: AppColors.onPrimaryContainer,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.1),
          ],
        ),
      );
  }
}

// App suggestion pill
class AppSuggestionPill extends StatelessWidget {
  final String label;
  final Color dotColor;
  final IconData? icon;

  const AppSuggestionPill({
    super.key,
    required this.label,
    required this.dotColor,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), // px-space-sm py-1
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppBorderRadius.full),
        color: AppColors.surfaceContainer,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6, // w-2 = 8px but 6 looks better
            height: 6, // h-2 = 8px
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: dotColor,
            ),
          ),
          const SizedBox(width: 6),
          if (icon != null) ...[
            Icon(icon, size: 12, color: AppColors.onSurfaceVariant),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: AppTextStyles.labelSm.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

// Zen Habit Garden Card
class ZenGardenCard extends StatelessWidget {
  final String streakText;
  final String description;
  final Widget? illustration;

  const ZenGardenCard({
    super.key,
    required this.streakText,
    required this.description,
    this.illustration,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16), // p-space-md
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppBorderRadius.md),
        color: AppColors.surfaceContainer,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 64, // w-16 = 64px
            height: 64, // h-16 = 64px
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24), // rounded-2xl
              color: AppColors.surfaceContainerHigh,
            ),
            child: Center(
              child: illustration ??
                  const _BonsaiIllustration(),
            ),
          ),
          const SizedBox(width: 16), // gap-space-md
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mindful Rhythm',
                  style: AppTextStyles.labelSm.copyWith(
                    color: AppColors.secondary,
                    letterSpacing: 0.1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  streakText,
                  style: AppTextStyles.bodyMd.copyWith(
                    color: AppColors.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: AppTextStyles.bodySm.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.1);
  }
}

class _BonsaiIllustration extends StatelessWidget {
  const _BonsaiIllustration();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 48,
      height: 48,
      child: CustomPaint(
        painter: _BonsaiPainter(),
      ),
    );
  }
}

class _BonsaiPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final scale = size.width / 48.0;

    // Trunk
    final trunkPaint = Paint()
      ..color = AppColors.outline
      ..strokeWidth = 2.5 * scale
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(centerX, centerY + 16 * scale),
      Offset(centerX, centerY + 4 * scale),
      trunkPaint,
    );

    // Left branch (sage mint)
    final leftBranchPaint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 2.5 * scale
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final leftBranch = Path();
    leftBranch.moveTo(centerX, centerY + 4 * scale);
    leftBranch.quadraticBezierTo(
      centerX - 10 * scale,
      centerY - 2 * scale,
      centerX - 10 * scale,
      centerY - 8 * scale,
    );
    canvas.drawPath(leftBranch, leftBranchPaint);

    // Right branch (tertiary)
    final rightBranchPaint = Paint()
      ..color = AppColors.tertiaryContainer
      ..strokeWidth = 2.5 * scale
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final rightBranch = Path();
    rightBranch.moveTo(centerX, centerY + 2 * scale);
    rightBranch.quadraticBezierTo(
      centerX + 10 * scale,
      centerY - 4 * scale,
      centerX + 10 * scale,
      centerY - 10 * scale,
    );
    canvas.drawPath(rightBranch, rightBranchPaint);

    // Leaves - left
    final leafPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.25)
      ..style = PaintingStyle.fill;
    final leftLeaf = Path();
    leftLeaf.addOval(Rect.fromCircle(
      center: Offset(centerX - 10 * scale, centerY - 8 * scale),
      radius: 6 * scale,
    ));
    canvas.drawPath(leftLeaf, leafPaint);

    // Leaves - right
    final rightLeafPaint = Paint()
      ..color = AppColors.tertiaryContainer.withValues(alpha: 0.25)
      ..style = PaintingStyle.fill;
    final rightLeaf = Path();
    rightLeaf.addOval(Rect.fromCircle(
      center: Offset(centerX + 10 * scale, centerY - 10 * scale),
      radius: 6 * scale,
    ));
    canvas.drawPath(rightLeaf, rightLeafPaint);

    // Glowing orb (animated pulse)
    final orbPaint = Paint()
      ..color = AppColors.secondary
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(centerX, centerY - 16 * scale),
      3 * scale,
      orbPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Global Friction Intensity Slider Card
class FrictionIntensityCard extends StatefulWidget {
  final int value;
  final ValueChanged<int>? onChanged;
  final List<FrictionProfile> profiles;

  const FrictionIntensityCard({
    super.key,
    required this.value,
    this.onChanged,
    this.profiles = const [
      FrictionProfile(
        level: 1,
        label: 'Gentle Breath (3s)',
        description: 'A swift 3-second breathing micro-pause to interrupt automatic finger taps.',
        icon: Icons.air,
      ),
      FrictionProfile(
        level: 2,
        label: 'Mindful Pause (5s)',
        description: 'A 5-second synchronized diaphragm breath calms the impulsive loop before launch.',
        icon: Icons.self_improvement,
      ),
      FrictionProfile(
        level: 3,
        label: 'Deep Reflection (10s)',
        description: '10-second full respiration cycle paired with an intentional release statement.',
        icon: Icons.psychology,
      ),
      FrictionProfile(
        level: 4,
        label: 'Zen Master (Hard Lock)',
        description: 'Complete lockout barrier during designated focus blocks. No bypass available.',
        icon: Icons.lock_reset,
      ),
    ],
  });

  @override
  State<FrictionIntensityCard> createState() => _FrictionIntensityCardState();
}

class FrictionProfile {
  final int level;
  final String label;
  final String description;
  final IconData icon;

  const FrictionProfile({
    required this.level,
    required this.label,
    required this.description,
    required this.icon,
  });
}

class _FrictionIntensityCardState extends State<FrictionIntensityCard> {
  late int _currentValue;
  late FrictionProfile _currentProfile;

  @override
  void initState() {
    super.initState();
    _currentValue = widget.value;
    _currentProfile = widget.profiles.firstWhere(
      (p) => p.level == _currentValue,
      orElse: () => widget.profiles[1],
    );
  }

  @override
  void didUpdateWidget(covariant FrictionIntensityCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      setState(() {
        _currentValue = widget.value;
        _currentProfile = widget.profiles.firstWhere(
          (p) => p.level == _currentValue,
          orElse: () => widget.profiles[1],
        );
      });
    }
  }

  void _onValueChanged(double value) {
    final newValue = value.round().clamp(1, 4);
    if (newValue != _currentValue) {
      setState(() {
        _currentValue = newValue;
        _currentProfile = widget.profiles.firstWhere(
          (p) => p.level == _currentValue,
          orElse: () => widget.profiles[1],
        );
      });
      Haptics.vibrate(HapticsType.medium);
      widget.onChanged?.call(_currentValue);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16), // p-space-md
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppBorderRadius.md),
        color: AppColors.surfaceContainerHigh,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                width: 32, // w-8 = 32px
                height: 32, // h-8 = 32px
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.surfaceContainerHighest,
                ),
                child: Center(
                  child: Icon(
                    Icons.bolt,
                    size: 18,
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
                      'Global Friction Intensity',
                      style: AppTextStyles.labelLg,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Applies tactile resistance to all locks',
                      style: AppTextStyles.bodySm.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              // Intensity label pill
              const SizedBox(width: 8),
              Flexible(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppBorderRadius.full),
                    color: AppColors.primaryContainer.withValues(alpha: 0.2),
                  ),
                  child: Text(
                    _currentProfile.label,
                    style: AppTextStyles.labelSm.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16), // gap-space-md

          // Slider
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 3,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
              activeTrackColor: AppColors.primary,
              inactiveTrackColor: AppColors.surfaceContainerLowest,
              thumbColor: AppColors.primary,
              overlayColor: AppColors.primary.withValues(alpha: 0.15),
              valueIndicatorColor: AppColors.primary,
              valueIndicatorTextStyle: AppTextStyles.labelSm.copyWith(color: AppColors.onPrimary),
            ),
            child: Slider(
              value: _currentValue.toDouble(),
              min: 1,
              max: 4,
              divisions: 3,
              label: _currentProfile.label,
              onChanged: _onValueChanged,
            ),
          ),

          // Step marks
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: widget.profiles.map((profile) {
                final isActive = profile.level == _currentValue;
                return Expanded(
                  child: Text(
                    profile.level == 1 ? 'Gentle (3s)' :
                    profile.level == 2 ? 'Mindful (5s)' :
                    profile.level == 3 ? 'Deep (10s)' : 'Zen Master',
                    style: AppTextStyles.labelSm.copyWith(
                      fontSize: 11,
                      color: isActive ? AppColors.primary : AppColors.onSurfaceVariant,
                      fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 16), // gap-space-md

          // Description
          Container(
            padding: const EdgeInsets.all(12), // p-space-sm
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppBorderRadius.DEFAULT),
              color: AppColors.surfaceContainerLow,
            ),
            child: Row(
              children: [
                Icon(
                  _currentProfile.icon,
                  size: 18,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 12), // gap-2
                Expanded(
                  child: Text(
                    _currentProfile.description,
                    style: AppTextStyles.bodySm.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 700.ms).slideY(begin: 0.1);
  }
}

// Modal Barrier Customizer
class BarrierCustomizerModal extends StatelessWidget {
  final String appName;
  final int selectedBarrier;
  final ValueChanged<int> onBarrierSelected;
  final VoidCallback onSave;
  final VoidCallback onClose;

  const BarrierCustomizerModal({
    super.key,
    required this.appName,
    required this.selectedBarrier,
    required this.onBarrierSelected,
    required this.onSave,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final barriers = [
      _BarrierOption(
        id: 1,
        title: 'Breath Pacer',
        description: 'Requires 1 slow deep breath',
        icon: Icons.air,
        iconColor: AppColors.primary,
        backgroundColor: AppColors.primaryContainer.withValues(alpha: 0.2),
      ),
      _BarrierOption(
        id: 2,
        title: 'Intent Prompt',
        description: 'Must type why you need to open',
        icon: Icons.edit_note,
        iconColor: AppColors.secondary,
        backgroundColor: AppColors.secondaryContainer.withValues(alpha: 0.3),
      ),
      _BarrierOption(
        id: 3,
        title: 'Strict Zen Shield',
        description: 'Hard lockout until scheduled recess',
        icon: Icons.lock_clock,
        iconColor: AppColors.tertiary,
        backgroundColor: AppColors.tertiaryContainer.withValues(alpha: 0.2),
      ),
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.7),
      ),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxWidth: 400),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainer,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppBorderRadius.lg),
            ),
            boxShadow: AppShadows.modalOverlay,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
              // Drag handle
              Container(
                width: 48,
                height: 4,
                margin: const EdgeInsets.only(top: 8, bottom: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(2),
                  color: AppColors.outlineVariant.withValues(alpha: 0.4),
                ),
              ),

              // Header
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$appName Barrier',
                            style: AppTextStyles.headlineSm,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Select friction mechanics',
                            style: AppTextStyles.bodySm.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: onClose,
                      icon: Icon(
                        Icons.close,
                        size: 18,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),

              const Divider(height: 1, color: AppColors.outlineVariant),

              // Options
              RadioGroup<int>(
                groupValue: selectedBarrier,
                onChanged: (v) {
                  if (v != null) onBarrierSelected(v);
                },
                child: Column(
                  children: barriers.asMap().entries.map((entry) {
                    final index = entry.key;
                    final option = entry.value;
                    final isSelected = selectedBarrier == option.id;

                    return Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => onBarrierSelected(option.id),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? option.backgroundColor
                                : AppColors.surfaceContainerHigh,
                            border: Border(
                              bottom: BorderSide(
                                color: index == barriers.length - 1
                                    ? Colors.transparent
                                    : AppColors.outlineVariant.withValues(alpha: 0.3),
                                width: 1,
                              ),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 32, // w-8 = 32px
                                height: 32, // h-8 = 32px
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: option.backgroundColor,
                                ),
                                child: Center(
                                  child: Icon(
                                    option.icon,
                                    size: 18,
                                    color: option.iconColor,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12), // gap-space-sm
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      option.title,
                                      style: AppTextStyles.labelLg.copyWith(
                                        color: AppColors.onSurface,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      option.description,
                                      style: AppTextStyles.bodySm.copyWith(
                                        color: AppColors.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Radio<int>(
                                value: option.id,
                                activeColor: AppColors.primary,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),

              // Save button
              Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  height: 48, // h-12 = 48px
                  child: ElevatedButton(
                    onPressed: onSave,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryContainer,
                      foregroundColor: AppColors.onPrimaryContainer,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppBorderRadius.full),
                      ),
                    ),
                    child: Text(
                      'Save Barrier Rule',
                      style: AppTextStyles.labelLg,
                    ),
                  ),
                ),
              ),

              // Safe area + floating navbar bottom padding
              SizedBox(height: MediaQuery.of(context).padding.bottom + 84),
            ],
          ),
          ),
        ),
      ),
    );
  }
}

class _BarrierOption {
  final int id;
  final String title;
  final String description;
  final IconData icon;
  final Color iconColor;
  final Color backgroundColor;

  const _BarrierOption({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.iconColor,
    required this.backgroundColor,
  });
}