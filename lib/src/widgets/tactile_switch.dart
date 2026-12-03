// Tactile Switch Pill - Exact implementation from Stitch design
import 'package:flutter/material.dart';
import 'package:haptic_feedback/haptic_feedback.dart';
import '../theme/app_theme.dart';

class TactileSwitch extends StatefulWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;
  final double width;
  final double height;
  final double thumbSize;
  final Color? activeTrackColor;
  final Color? inactiveTrackColor;
  final Color? activeThumbColor;
  final Color? inactiveThumbColor;
  final Widget? activeThumbIcon;
  final Widget? inactiveThumbIcon;
  final Duration animationDuration;
  final Curve animationCurve;

  const TactileSwitch({
    super.key,
    required this.value,
    this.onChanged,
    this.width = 64,
    this.height = 36,
    this.thumbSize = 28,
    this.activeTrackColor,
    this.inactiveTrackColor,
    this.activeThumbColor,
    this.inactiveThumbColor,
    this.activeThumbIcon,
    this.inactiveThumbIcon,
    this.animationDuration = const Duration(milliseconds: 300),
    this.animationCurve = Curves.easeOutCubic,
  });

  @override
  State<TactileSwitch> createState() => _TactileSwitchState();
}

class _TactileSwitchState extends State<TactileSwitch>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _thumbPosition;
  late Animation<Color?> _trackColor;
  late Animation<Color?> _thumbColor;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.animationDuration,
    );

    _thumbPosition = Tween<double>(
      begin: 4.0, // inset from left
      end: widget.width - widget.thumbSize - 4.0,
    ).animate(CurvedAnimation(parent: _controller, curve: widget.animationCurve));

    _trackColor = ColorTween(
      begin: widget.inactiveTrackColor ?? AppColors.surfaceContainerHighest,
      end: widget.activeTrackColor ?? AppColors.primaryContainer,
    ).animate(_controller);

    _thumbColor = ColorTween(
      begin: widget.inactiveThumbColor ?? AppColors.surfaceContainerLowest,
      end: widget.activeThumbColor ?? AppColors.surfaceContainerLowest,
    ).animate(_controller);

    if (widget.value) {
      _controller.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(covariant TactileSwitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      if (widget.value) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    if (widget.onChanged == null) return;

    Haptics.vibrate(HapticsType.medium);

    final newValue = !widget.value;
    widget.onChanged!(newValue);

    if (newValue) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _toggle,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Container(
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppBorderRadius.full),
              color: _trackColor.value,
              boxShadow: widget.value
                  ? AppShadows.glowPrimary(0.35)
                  : null,
              border: Border.all(
                color: widget.value
                    ? Colors.transparent
                    : AppColors.outlineVariant.withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            child: Stack(
              children: [
                // Track background shine
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppBorderRadius.full),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.white.withValues(alpha: 0.05),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
                // Thumb
                Positioned(
                  left: _thumbPosition.value,
                  top: (widget.height - widget.thumbSize) / 2,
                  child: AnimatedScale(
                    scale: 1.0,
                    duration: const Duration(milliseconds: 100),
                    child: Container(
                      width: widget.thumbSize,
                      height: widget.thumbSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _thumbColor.value,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.3),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                          BoxShadow(
                            color: Colors.white.withValues(alpha: 0.1),
                            blurRadius: 1,
                            offset: const Offset(0, -1),
                          ),
                        ],
                      ),
                      child: Center(
                        child: widget.value
                            ? (widget.activeThumbIcon ??
                                const Icon(
                                  Icons.check,
                                  size: 16,
                                  color: AppColors.primary,
                                ))
                            : (widget.inactiveThumbIcon ??
                                Icon(
                                  Icons.close,
                                  size: 16,
                                  color: AppColors.onSurfaceVariant.withValues(alpha: 0.7),
                                )),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// Compact Tactile Toggle for App Cards (wider, with icon)
class AppCardTactileToggle extends StatefulWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? semanticLabel;

  const AppCardTactileToggle({
    super.key,
    required this.value,
    this.onChanged,
    this.semanticLabel,
  });

  @override
  State<AppCardTactileToggle> createState() => _AppCardTactileToggleState();
}

class _AppCardTactileToggleState extends State<AppCardTactileToggle>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _thumbPosition;
  late Animation<Color?> _trackColor;
  late Animation<double> _thumbScale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _thumbPosition = Tween<double>(
      begin: 3.0,
      end: 15.0, // 48px track - 2px padding - 28px thumb - 3px inset
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    _trackColor = ColorTween(
      begin: AppColors.surfaceContainerHighest,
      end: AppColors.primaryContainer,
    ).animate(_controller);

    _thumbScale = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    if (widget.value) {
      _controller.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(covariant AppCardTactileToggle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      if (widget.value) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    if (widget.onChanged == null) return;

    Haptics.vibrate(HapticsType.medium);

    final newValue = !widget.value;
    widget.onChanged!(newValue);

    if (newValue) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: widget.semanticLabel ?? 'Toggle protection',
      button: true,
      checked: widget.value,
      child: GestureDetector(
        onTap: _toggle,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Container(
              width: 48, // w-16 = 64px but visual is 48px with padding
              height: 36, // h-9 = 36px
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppBorderRadius.full),
                color: _trackColor.value,
                boxShadow: widget.value
                    ? [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.35),
                          blurRadius: 16,
                          offset: const Offset(0, 0),
                        ),
                      ]
                    : null,
              ),
              padding: const EdgeInsets.all(1),
              child: Stack(
                children: [
                  // Thumb
                  Positioned(
                    left: _thumbPosition.value,
                    top: 3,
                    child: AnimatedScale(
                      scale: _thumbScale.value,
                      duration: const Duration(milliseconds: 100),
                      child: Container(
                        width: 28, // w-7 = 28px
                        height: 28, // h-7 = 28px
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.surfaceContainerLowest,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.3),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Center(
                          child: widget.value
                              ? const Icon(
                                  Icons.check,
                                  size: 16,
                                  color: AppColors.primary,
                                )
                              : Icon(
                                  Icons.close,
                                  size: 16,
                                  color: AppColors.onSurfaceVariant.withValues(alpha: 0.7),
                                ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}