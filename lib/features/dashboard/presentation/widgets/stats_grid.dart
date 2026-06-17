import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/stat_card.dart';
import '../providers/dashboard_provider.dart';

class StatsGrid extends StatelessWidget {
  final DashboardStats stats;

  const StatsGrid({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 480;
    final cards = [
      StatCard(
        icon: Icons.notifications_active_outlined,
        label: 'Active',
        value: stats.active.toString(),
        color: AppColors.primary,
      ),
      StatCard(
        icon: Icons.near_me_outlined,
        label: 'In range now',
        value: stats.withinRange.toString(),
        color: AppColors.secondary,
      ),
      StatCard(
        icon: Icons.check_circle_outline,
        label: 'Completed',
        value: stats.completed.toString(),
        color: AppColors.success,
      ),
      StatCard(
        icon: Icons.layers_outlined,
        label: 'Total',
        value: stats.total.toString(),
        color: AppColors.info,
      ),
    ];

    return GridView.count(
      crossAxisCount: isWide ? 4 : 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: AppSpacing.md,
      crossAxisSpacing: AppSpacing.md,
      childAspectRatio: isWide ? 1.4 : 1.3,
      children: cards,
    );
  }
}
