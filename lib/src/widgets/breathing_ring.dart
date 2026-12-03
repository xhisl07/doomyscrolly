// Breathing Ring & Progress Ring Widgets - Exact implementation from Stitch design
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:haptic_feedback/haptic_feedback.dart';
import '../theme/app_theme.dart';

class BreathingRing extends StatefulWidget {
  final double size;
  final double strokeWidth;
  final double progress; // 0.0 to 1.0
  final Color trackColor;
  final Color progressColor;
  final Color glowColor;
  final bool animate;
  final Duration animationDuration;
  final Widget? centerChild;
  final VoidCallback? onTap;
  final String? semanticLabel;

  const BreathingRing({
    super.key,
    this.size = 192, // w-48 = 192px
    this.strokeWidth = 7,
    this.progress = 0.0,
    this.trackColor = AppColors.surfaceContainerHighest,
    this.progressColor = AppColors.primary,
    this.glowColor = AppColors.primary,
    this.animate = true,
    this.animationDuration = const Duration(milliseconds: 700),
    this.centerChild,
    this.onTap,
    this.semanticLabel,
  });

  @override
  State<BreathingRing> createState() => _BreathingRingState();
}

class _BreathingRingState extends State<BreathingRing>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );

    _rotationAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(_controller);

    if (widget.animate) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant BreathingRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animate != widget.animate) {
      if (widget.animate) {
        _controller.repeat();
      } else {
        _controller.stop();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final radius = (widget.size - widget.strokeWidth) / 2;

    return Semantics(
      label: widget.semanticLabel ?? 'Protection status',
      value: '${(widget.progress * 100).round()}%',
      child: GestureDetector(
        onTap: widget.onTap,
        child: SizedBox(
          width: widget.size,
          height: widget.size,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              // Ambient glow aura
              if (widget.progress > 0)
                Positioned.fill(
                  child: OverflowBox(
                    maxWidth: widget.size + 32,
                    maxHeight: widget.size + 32,
                    child: Container(
                      width: widget.size + 32,
                      height: widget.size + 32,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: widget.glowColor.withValues(alpha: 0.18),
                            blurRadius: 48,
                            spreadRadius: 0,
                          ),
                        ],
                      ),
                    ).animate(onPlay: (controller) => controller.repeat())
                        .scale(
                          begin: const Offset(0.95, 0.95),
                          end: const Offset(1.05, 1.05),
                          duration: 2000.ms,
                          curve: Curves.easeInOut,
                        )
                        .then()
                        .scale(
                          begin: const Offset(1.05, 1.05),
                          end: const Offset(0.95, 0.95),
                          duration: 2000.ms,
                          curve: Curves.easeInOut,
                        ),
                  ),
                ),

              // Background track
              CustomPaint(
                size: Size(widget.size, widget.size),
                painter: _RingPainter(
                  radius: radius,
                  strokeWidth: widget.strokeWidth,
                  color: widget.trackColor.withValues(alpha: 0.4),
                ),
              ),

              // Progress arc (rotating gently when active)
              if (widget.progress > 0)
                AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    return CustomPaint(
                      size: Size(widget.size, widget.size),
                      painter: _RingPainter(
                        radius: radius,
                        strokeWidth: widget.strokeWidth,
                        color: widget.progressColor,
                        progress: widget.progress,
                        rotation: widget.animate
                            ? -90 + _rotationAnimation.value * 360
                            : -90,
                      ),
                    );
                  },
                ),

              // Center child
              if (widget.centerChild != null)
                widget.centerChild!,
            ],
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double radius;
  final double strokeWidth;
  final Color color;
  final double? progress;
  final double rotation;

  _RingPainter({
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
  bool shouldRepaint(covariant _RingPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.progress != progress ||
        oldDelegate.rotation != rotation;
  }
}

// Compact Progress Ring for Setup Screen
class CompactProgressRing extends StatelessWidget {
  final double size;
  final double strokeWidth;
  final double progress; // 0.0 to 1.0
  final int completed;
  final int total;
  final Color trackColor;
  final Color progressColor;
  final Color textColor;
  final Duration animationDuration;

  const CompactProgressRing({
    super.key,
    this.size = 80, // w-20 = 80px
    this.strokeWidth = 6,
    required this.progress,
    required this.completed,
    required this.total,
    this.trackColor = const Color(0xFF262A35), // surfaceContainerHigh
    this.progressColor = AppColors.primary,
    this.textColor = AppColors.primary,
    this.animationDuration = const Duration(milliseconds: 700),
  });

  @override
  Widget build(BuildContext context) {
    final radius = (size - strokeWidth) / 2;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Track
          CustomPaint(
            size: Size(size, size),
            painter: _RingPainter(
              radius: radius,
              strokeWidth: strokeWidth,
              color: trackColor,
            ),
          ),
          // Progress with animation
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0.0, end: progress.clamp(0.0, 1.0)),
            duration: animationDuration,
            curve: Curves.easeOutCubic,
            builder: (context, value, child) {
              return CustomPaint(
                size: Size(size, size),
                painter: _RingPainter(
                  radius: radius,
                  strokeWidth: strokeWidth,
                  color: progressColor,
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
                  color: textColor,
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
    );
  }
}

// Linear Breathing Progress Bar for Snooze Slider
class TactileSlider extends StatefulWidget {
  final double value;
  final double min;
  final double max;
  final double divisions;
  final ValueChanged<double>? onChanged;
  final String? label;
  final List<String>? stepLabels;
  final Color activeColor;
  final Color inactiveColor;
  final Color thumbColor;
  final double trackHeight;
  final double thumbRadius;

  const TactileSlider({
    super.key,
    required this.value,
    this.min = 0,
    this.max = 30,
    this.divisions = 6,
    this.onChanged,
    this.label,
    this.stepLabels,
    this.activeColor = AppColors.primary,
    this.inactiveColor = AppColors.surfaceContainerHighest,
    this.thumbColor = AppColors.primary,
    this.trackHeight = 4,
    this.thumbRadius = 10,
  });

  @override
  State<TactileSlider> createState() => _TactileSliderState();
}

class _TactileSliderState extends State<TactileSlider> {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null)
          Text(
            widget.label!,
            style: AppTextStyles.labelMd.copyWith(color: AppColors.secondary),
          ).animate().fadeIn(duration: 300.ms),

        const SizedBox(height: 8),

        // Slider track with custom painter
        GestureDetector(
          onHorizontalDragUpdate: (details) {
            if (widget.onChanged == null) return;
            final renderBox = context.findRenderObject() as RenderBox?;
            if (renderBox == null) return;
            final localPos = renderBox.globalToLocal(details.globalPosition);
            final width = renderBox.size.width;
            final ratio = (localPos.dx / width).clamp(0.0, 1.0);
            final newValue = widget.min + (widget.max - widget.min) * ratio;
            // Snap to divisions
            final step = (widget.max - widget.min) / widget.divisions;
            final snappedValue = (newValue / step).round() * step;
            widget.onChanged!(snappedValue.clamp(widget.min, widget.max));
            Haptics.vibrate(HapticsType.light);
          },
          onTapDown: (details) {
            if (widget.onChanged == null) return;
            final renderBox = context.findRenderObject() as RenderBox?;
            if (renderBox == null) return;
            final localPos = renderBox.globalToLocal(details.globalPosition);
            final width = renderBox.size.width;
            final ratio = (localPos.dx / width).clamp(0.0, 1.0);
            final newValue = widget.min + (widget.max - widget.min) * ratio;
            final step = (widget.max - widget.min) / widget.divisions;
            final snappedValue = (newValue / step).round() * step;
            widget.onChanged!(snappedValue.clamp(widget.min, widget.max));
            Haptics.vibrate(HapticsType.medium);
          },
          child: CustomPaint(
            size: Size(double.infinity, 40),
            painter: _TactileSliderPainter(
              value: widget.value,
              min: widget.min,
              max: widget.max,
              divisions: widget.divisions,
              activeColor: widget.activeColor,
              inactiveColor: widget.inactiveColor,
              thumbColor: widget.thumbColor,
              trackHeight: widget.trackHeight,
              thumbRadius: widget.thumbRadius,
            ),
          ),
        ),

        // Step labels
        if (widget.stepLabels != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: widget.stepLabels!.map((label) {
                return Text(
                  label,
                  style: AppTextStyles.labelSm.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                );
              }).toList(),
            ),
          ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.2),
      ],
    );
  }
}

class _TactileSliderPainter extends CustomPainter {
  final double value;
  final double min;
  final double max;
  final double divisions;
  final Color activeColor;
  final Color inactiveColor;
  final Color thumbColor;
  final double trackHeight;
  final double thumbRadius;

  _TactileSliderPainter({
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.activeColor,
    required this.inactiveColor,
    required this.thumbColor,
    required this.trackHeight,
    required this.thumbRadius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final trackY = size.height / 2;
    final trackRect = Rect.fromLTWH(
      thumbRadius,
      trackY - trackHeight / 2,
      size.width - 2 * thumbRadius,
      trackHeight,
    );

    // Inactive track
    final inactivePaint = Paint()
      ..color = inactiveColor
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(trackRect, Radius.circular(trackHeight / 2)),
      inactivePaint,
    );

    // Active track
    final ratio = (value - min) / (max - min);
    final activeWidth = trackRect.width * ratio;
    final activeRect = Rect.fromLTWH(
      trackRect.left,
      trackRect.top,
      activeWidth,
      trackHeight,
    );
    final activePaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(activeRect, Radius.circular(trackHeight / 2)),
      activePaint,
    );

    // Division marks
    final markPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.1)
      ..strokeWidth = 1;
    for (int i = 1; i < divisions; i++) {
      final x = trackRect.left + trackRect.width * (i / divisions);
      canvas.drawLine(
        Offset(x, trackY - 4),
        Offset(x, trackY + 4),
        markPaint,
      );
    }

    // Thumb
    final thumbX = trackRect.left + activeWidth;
    final thumbShadow = Paint()
      ..color = Colors.black.withValues(alpha: 0.3)
      ..style = PaintingStyle.fill;
    final thumbPaint = Paint()
      ..color = thumbColor
      ..style = PaintingStyle.fill;

    // Shadow
    canvas.drawCircle(
      Offset(thumbX + 1, trackY + 1),
      thumbRadius,
      thumbShadow,
    );
    // Thumb
    canvas.drawCircle(
      Offset(thumbX, trackY),
      thumbRadius,
      thumbPaint,
    );
    // Highlight
    final highlightPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.2)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(thumbX - 2, trackY - 2),
      thumbRadius * 0.4,
      highlightPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _TactileSliderPainter oldDelegate) {
    return oldDelegate.value != value;
  }
}