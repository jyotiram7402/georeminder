import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../services/hive_service.dart';
import '../../../../shared/widgets/stat_card.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../dashboard/presentation/providers/dashboard_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final stats = ref.watch(dashboardStatsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            onPressed: () => context.push(AppRoutes.settings),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Center(
            child: Column(
              children: [
                _Avatar(
                  photoUrl: user?.photoUrl,
                  initials: user?.initials ?? 'U',
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  user?.displayName ?? 'User',
                  style: context.text.headlineSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  user?.email ?? '',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text('Statistics', style: context.text.titleMedium),
          const SizedBox(height: AppSpacing.md),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: AppSpacing.md,
            crossAxisSpacing: AppSpacing.md,
            childAspectRatio: 1.3,
            children: [
              StatCard(
                icon: Icons.notifications_active_outlined,
                label: 'Active',
                value: stats.active.toString(),
                color: AppColors.primary,
              ),
              StatCard(
                icon: Icons.check_circle_outline,
                label: 'Completed',
                value: stats.completed.toString(),
                color: AppColors.success,
              ),
              StatCard(
                icon: Icons.layers_outlined,
                label: 'Total reminders',
                value: stats.total.toString(),
                color: AppColors.info,
              ),
              StatCard(
                icon: Icons.place_outlined,
                label: 'Saved places',
                value:
                    HiveService.instance.locations.length.toString(),
                color: AppColors.accent,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          OutlinedButton.icon(
            onPressed: () async {
              await ref.read(authActionsProvider.notifier).signOut();
              if (context.mounted) {
                context.go(AppRoutes.login);
              }
            },
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Sign out'),
          ),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final String? photoUrl;
  final String initials;

  const _Avatar({required this.initials, this.photoUrl});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 96,
      height: 96,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.secondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: photoUrl != null && photoUrl!.isNotEmpty
          ? ClipOval(
              child: CachedNetworkImage(
                imageUrl: photoUrl!,
                width: 92,
                height: 92,
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(color: AppColors.primary),
                errorWidget: (_, __, ___) => _initialsAvatar(context),
              ),
            )
          : _initialsAvatar(context),
    );
  }

  Widget _initialsAvatar(BuildContext context) {
    return Text(
      initials,
      style: context.text.headlineMedium?.copyWith(
        color: Colors.white,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}
