// Permissions Setup Screen - Exact implementation from Stitch design
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';
import '../widgets/permission_card.dart';

class PermissionsScreen extends StatefulWidget {
  final List<PermissionItem> permissions;
  final VoidCallback? onVerifyAll;
  final VoidCallback? onOpenAccessibilitySettings;
  final VoidCallback? onOpenOverlaySettings;
  final VoidCallback? onOpenUsageStatsSettings;
  final VoidCallback? onOpenNotificationSettings;
  final VoidCallback? onRunDiagnostics;

  const PermissionsScreen({
    super.key,
    required this.permissions,
    this.onVerifyAll,
    this.onOpenAccessibilitySettings,
    this.onOpenOverlaySettings,
    this.onOpenUsageStatsSettings,
    this.onOpenNotificationSettings,
    this.onRunDiagnostics,
  });

  @override
  State<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends State<PermissionsScreen> {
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
                  _buildIntroSection(),
                  const SizedBox(height: 24), // gap-space-lg

                  // Use PermissionsList widget for the main content
                  PermissionsList(
                    permissions: widget.permissions,
                    onVerifyAll: widget.onVerifyAll,
                  ),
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
                  Icons.tune,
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
                    'Setup',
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

  Widget _buildIntroSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header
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
            Text(
              'Permissions Required',
              style: AppTextStyles.labelSm.copyWith(
                color: AppColors.primary,
                letterSpacing: 0.08,
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),

        Text(
          'Grant these Android safeguards to enable mindful intervention across apps.',
          style: AppTextStyles.bodySm.copyWith(
            color: AppColors.onSurfaceVariant,
            height: 1.5,
          ),
        ),
      ],
    ).animate().fadeIn(duration: 300.ms).slideY(begin: -0.1);
  }
}