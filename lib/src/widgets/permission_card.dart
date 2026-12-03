// Permission Cards & Setup Screen Widgets - Exact implementation from Stitch design
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:haptic_feedback/haptic_feedback.dart';
import '../theme/app_theme.dart';

class PermissionCard extends StatefulWidget {
  final String title;
  final String description;
  final IconData icon;
  final Color iconColor;
  final Color backgroundColor;
  final bool isGranted;
  final String grantedLabel;
  final String? featureLabel;
  final Color? featureColor;
  final VoidCallback? onTap;
  final Widget? trailing;

  const PermissionCard({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.iconColor,
    required this.backgroundColor,
    required this.isGranted,
    this.grantedLabel = 'Granted ✓',
    this.featureLabel,
    this.featureColor,
    this.onTap,
    this.trailing,
  });

  @override
  State<PermissionCard> createState() => _PermissionCardState();
}

class _PermissionCardState extends State<PermissionCard>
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
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.99).animate(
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
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppBorderRadius.md),
                color: AppColors.surfaceContainerHigh,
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
                  Padding(
                    padding: const EdgeInsets.all(16), // p-space-md
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Icon container
                        Container(
                          width: 44, // w-11 = 44px
                          height: 44, // h-11 = 44px
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: widget.backgroundColor,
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
                              widget.icon,
                              size: 22,
                              color: widget.iconColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16), // gap-space-md

                        // Title and description
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.title,
                                style: AppTextStyles.headlineSm,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                widget.description,
                                style: AppTextStyles.bodySm.copyWith(
                                  color: AppColors.onSurfaceVariant,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Bottom section with feature label and action
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Row(
                      children: [
                        if (widget.featureLabel != null)
                          Expanded(
                            child: Row(
                              children: [
                                Container(
                                  width: 6, // w-1.5 = 6px
                                  height: 6, // h-1.5 = 6px
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: widget.featureColor ?? AppColors.primary,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    widget.featureLabel!,
                                    style: AppTextStyles.labelSm.copyWith(
                                      color: AppColors.onSurfaceVariant,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          const Spacer(),

                        const SizedBox(width: 8),

                        // Action button/pill
                        widget.trailing ??
                            (widget.isGranted
                                ? _GrantedPill(
                                    label: widget.grantedLabel,
                                    onTap: widget.onTap,
                                  )
                                : _GrantButton(
                                    onTap: widget.onTap,
                                  )),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _GrantedPill extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;

  const _GrantedPill({
    required this.label,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppBorderRadius.full),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10), // px-space-md py-1.5
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppBorderRadius.full),
            color: AppColors.primaryContainer.withValues(alpha: 0.2),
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
              Text(
                label,
                style: AppTextStyles.labelMd.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right,
                size: 16,
                color: AppColors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GrantButton extends StatelessWidget {
  final VoidCallback? onTap;

  const _GrantButton({
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppBorderRadius.full),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10), // px-space-md py-1.5
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppBorderRadius.full),
            color: AppColors.primaryContainer.withValues(alpha: 0.2),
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
              Text(
                'Grant Access',
                style: AppTextStyles.labelMd.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right,
                size: 16,
                color: AppColors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Privacy Guarantee Banner
class PrivacyGuaranteeBanner extends StatelessWidget {
  const PrivacyGuaranteeBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), // px-space-md py-space-sm
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppBorderRadius.full),
        color: AppColors.surfaceContainerLow,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(
            Icons.verified_user,
            size: 18,
            color: AppColors.primary,
          ),
          const SizedBox(width: 12), // gap-space-sm
          Expanded(
            child: Text(
              '100% on-device processing. No network telemetry or keystroke logging.',
              style: AppTextStyles.labelSm.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ),
          Icon(
            Icons.lock,
            size: 16,
            color: AppColors.primary,
          ),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms).slideY(begin: -0.1);
  }
}

// Hero Status Card with Progress Ring
class HeroStatusCard extends StatelessWidget {
  final int completed;
  final int total;
  final String title;
  final String subtitle;
  final String description;
  final List<String> features;
  final Color ringProgressColor;

  const HeroStatusCard({
    super.key,
    required this.completed,
    required this.total,
    required this.title,
    required this.subtitle,
    required this.description,
    this.features = const [],
    this.ringProgressColor = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    final progress = total > 0 ? completed / total : 0.0;

    return Container(
      clipBehavior: Clip.antiAlias,
      padding: const EdgeInsets.all(24), // p-space-lg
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
      child: Stack(
        children: [
          // Ambient glow
          Positioned(
            right: -40,
            bottom: -40,
            child: Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primaryContainer.withValues(alpha: 0.1),
              ),
            ).animate(onPlay: (controller) => controller.repeat())
                .scale(
                  begin: const Offset(0.9, 0.9),
                  end: const Offset(1.1, 1.1),
                  duration: 3000.ms,
                  curve: Curves.easeInOut,
                ),
          ),

          // Content
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Text content
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.primary,
                              ),
                            ).animate(onPlay: (controller) => controller.repeat())
                                .scale(
                                  begin: const Offset(0.8, 0.8),
                                  end: const Offset(1.2, 1.2),
                                  duration: 1000.ms,
                                  curve: Curves.easeInOut,
                                ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                title,
                                style: AppTextStyles.labelSm.copyWith(
                                  color: AppColors.primary,
                                  letterSpacing: 0.08,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          subtitle,
                          style: AppTextStyles.headlineMd,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          description,
                          style: AppTextStyles.bodySm.copyWith(
                            color: AppColors.onSurfaceVariant,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 16), // gap-space-md

                  // Progress Ring
                  SizedBox(
                    width: 80, // w-20 = 80px
                    height: 80, // h-20 = 80px
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Track
                        CustomPaint(
                          size: const Size(80, 80),
                          painter: _ProgressRingPainter(
                            radius: 30,
                            strokeWidth: 6,
                            color: AppColors.surfaceContainerHigh,
                          ),
                        ),
                        // Progress
                        TweenAnimationBuilder<double>(
                          tween: Tween<double>(
                            begin: 0.0,
                            end: progress.clamp(0.0, 1.0),
                          ),
                          duration: const Duration(milliseconds: 700),
                          curve: Curves.easeOutCubic,
                          builder: (context, value, child) {
                            return CustomPaint(
                              size: const Size(80, 80),
                              painter: _ProgressRingPainter(
                                radius: 30,
                                strokeWidth: 6,
                                color: ringProgressColor,
                                progress: value,
                                rotation: -90,
                              ),
                            );
                          },
                        ),
                        // Center text
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '$completed/$total',
                              style: AppTextStyles.headlineSm.copyWith(
                                color: ringProgressColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'READY',
                              style: AppTextStyles.labelSm.copyWith(
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              if (features.isNotEmpty) ...[
                const SizedBox(height: 16), // mt-space-md
                const SizedBox(height: 8), // pt-space-sm
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  children: features.map((feature) {
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.check_circle,
                          size: 16,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            feature,
                            style: AppTextStyles.labelSm.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1);
  }
}

class _ProgressRingPainter extends CustomPainter {
  final double radius;
  final double strokeWidth;
  final Color color;
  final double? progress;
  final double rotation;

  _ProgressRingPainter({
    required this.radius,
    required this.strokeWidth,
    required this.color,
    this.progress,
    this.rotation = -90,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    if (progress != null) {
      final clamped = progress!.clamp(0.0, 1.0);
      if (clamped <= 0) return;
      final startAngle = rotation * math.pi / 180;
      final sweepAngle = 2 * math.pi * clamped;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        paint,
      );
    } else {
      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ProgressRingPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.progress != progress ||
        oldDelegate.rotation != rotation;
  }
}

// Android Diagnostic Card
class AndroidDiagnosticCard extends StatelessWidget {
  final String memoryUsage;
  final String batteryUsage;
  final bool isLive;

  const AndroidDiagnosticCard({
    super.key,
    this.memoryUsage = '18MB',
    this.batteryUsage = '< 0.8%/day',
    this.isLive = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16), // p-space-md
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppBorderRadius.md),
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
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(
                      Icons.terminal,
                      size: 18,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Android Diagnostic Engine',
                        style: AppTextStyles.labelMd.copyWith(
                          color: AppColors.primary,
                          letterSpacing: 0.08,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppBorderRadius.full),
                  color: AppColors.surfaceContainerHighest,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primary,
                      ),
                    ).animate(onPlay: (controller) => controller.repeat())
                        .scale(
                          begin: const Offset(0.8, 0.8),
                          end: const Offset(1.2, 1.2),
                          duration: 1000.ms,
                          curve: Curves.easeInOut,
                        ),
                    const SizedBox(width: 4),
                    Text(
                      'Live',
                      style: AppTextStyles.labelSm.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'All background daemons running smoothly.',
            style: AppTextStyles.bodySm.copyWith(
              color: AppColors.onSurface,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Row(
                children: [
                  Icon(Icons.memory, size: 15, color: AppColors.onSurfaceVariant),
                  const SizedBox(width: 4),
                  Text(
                    'Memory: $memoryUsage',
                    style: AppTextStyles.labelSm.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 24),
              Row(
                children: [
                  Icon(Icons.battery_saver, size: 15, color: AppColors.onSurfaceVariant),
                  const SizedBox(width: 4),
                  Text(
                    'Battery: $batteryUsage',
                    style: AppTextStyles.labelSm.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.1);
  }
}

// Primary Action Button - Verify All Permissions
class VerifyPermissionsButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final String initialText;
  final String verifyingText;
  final String successText;
  final bool allGranted;

  const VerifyPermissionsButton({
    super.key,
    this.onPressed,
    this.initialText = 'Verify All Permissions',
    this.verifyingText = 'Auditing System Daemons...',
    this.successText = 'All 4 Safeguards Confirmed',
    this.allGranted = true,
  });

  @override
  State<VerifyPermissionsButton> createState() => _VerifyPermissionsButtonState();
}

class _VerifyPermissionsButtonState extends State<VerifyPermissionsButton> {
  String _buttonText = '';
  Color _buttonColor = AppColors.primary;
  bool _isVerifying = false;

  @override
  void initState() {
    super.initState();
    _buttonText = widget.initialText;
  }

  Future<void> _handlePress() async {
    if (_isVerifying) return;

    setState(() {
      _isVerifying = true;
      _buttonText = widget.verifyingText;
    });

    Haptics.vibrate(HapticsType.medium);

    widget.onPressed?.call();

    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;

    setState(() {
      _buttonText = widget.allGranted ? widget.successText : 'Permissions Refreshed';
      _buttonColor = widget.allGranted ? AppColors.primaryContainer : AppColors.surfaceContainerHighest;
    });

    await Future.delayed(const Duration(milliseconds: 2200));

    if (mounted) {
      setState(() {
        _buttonText = widget.initialText;
        _buttonColor = AppColors.primary;
        _isVerifying = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: double.infinity,
      height: 56, // h-14 = 56px
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppBorderRadius.full),
        color: _buttonColor,
        boxShadow: [
          BoxShadow(
            color: _buttonColor == AppColors.primary
                ? AppColors.primary.withValues(alpha: 0.28)
                : Colors.transparent,
            blurRadius: 24,
            offset: const Offset(0, 0),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _isVerifying ? null : _handlePress,
          borderRadius: BorderRadius.circular(AppBorderRadius.full),
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.verified,
                  size: 22,
                  color: _buttonColor == AppColors.primary
                      ? AppColors.onPrimary
                      : AppColors.onPrimaryContainer,
                ),
                const SizedBox(width: 12),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Text(
                    _buttonText,
                    key: ValueKey(_buttonText),
                    style: AppTextStyles.labelLg.copyWith(
                      fontWeight: FontWeight.bold,
                      color: _buttonColor == AppColors.primary
                          ? AppColors.onPrimary
                          : AppColors.onPrimaryContainer,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.1);
  }
}

// Setup screen permissions list
class PermissionsList extends StatelessWidget {
  final List<PermissionItem> permissions;
  final VoidCallback? onVerifyAll;

  const PermissionsList({
    super.key,
    required this.permissions,
    this.onVerifyAll,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Privacy banner
        const PrivacyGuaranteeBanner(),

        const SizedBox(height: 16), // gap-space-lg

        // Hero status card
        HeroStatusCard(
          completed: permissions.where((p) => p.isGranted).length,
          total: permissions.length,
          title: 'System Safeguards',
          subtitle: 'Active Protection',
          description: 'All ambient shields are calibrated and enforcing mindful pauses.',
          features: [
            'Reels & Shorts Intercept',
            'Zero Latency Loop',
          ],
        ),

        const SizedBox(height: 16), // gap-space-lg

        // Permission cards
        ...permissions.asMap().entries.map((entry) {
          final index = entry.key;
          final permission = entry.value;

          return Padding(
            padding: EdgeInsets.only(
              bottom: index == permissions.length - 1 ? 0 : 8,
            ),
            child: PermissionCard(
              title: permission.title,
              description: permission.description,
              icon: permission.icon,
              iconColor: permission.iconColor,
              backgroundColor: permission.backgroundColor,
              isGranted: permission.isGranted,
              featureLabel: permission.featureLabel,
              featureColor: permission.featureColor,
              onTap: permission.onTap,
            ),
          );
        }),

        const SizedBox(height: 16), // gap-space-lg

        // Diagnostic card
        const AndroidDiagnosticCard(),

        const SizedBox(height: 16), // gap-space-lg

        // Verify button
        VerifyPermissionsButton(
          onPressed: onVerifyAll,
          allGranted: permissions.every((p) => p.isGranted),
          successText: 'All ${permissions.length} Safeguards Confirmed',
        ),

        const SizedBox(height: 12), // mt-space-sm

        // Footer note
        Center(
          child: Text(
            'You can re-configure or withdraw individual access anytime in Android Settings.',
            style: AppTextStyles.labelSm.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ),

        const SizedBox(height: 40), // Bottom padding for nav bar
      ],
    );
  }
}

class PermissionItem {
  final String title;
  final String description;
  final IconData icon;
  final Color iconColor;
  final Color backgroundColor;
  final bool isGranted;
  final String? featureLabel;
  final Color? featureColor;
  final VoidCallback? onTap;

  const PermissionItem({
    required this.title,
    required this.description,
    required this.icon,
    required this.iconColor,
    required this.backgroundColor,
    required this.isGranted,
    this.featureLabel,
    this.featureColor,
    this.onTap,
  });
}