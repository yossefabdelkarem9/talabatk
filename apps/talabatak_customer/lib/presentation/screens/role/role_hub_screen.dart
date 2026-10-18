import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:talabatak_customer/core/theme/app_colors.dart';
import 'package:talabatak_customer/core/theme/app_typography.dart';
import 'package:talabatak_customer/presentation/providers/auth_provider.dart';
import 'package:talabatak_customer/presentation/screens/profile/profile_screen.dart';

/// Landing hub for each non-customer role (driver / merchant / admin).
///
/// Unified App — Phase U2 replaces [child] with the fully ported
/// role modules; until then each hub is a branded shell whose
/// representative slot is live.
class RoleHubScreen extends StatelessWidget {
  const RoleHubScreen({
    super.key,
    required this.roleTitle,
    required this.roleSubtitle,
    required this.icon,
    required this.child,
  });

  final String roleTitle;
  final String roleSubtitle;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 148,
            automaticallyImplyLeading: false,
            backgroundColor: AppColors.background,
            foregroundColor: AppColors.textPrimary,
            actions: [
              IconButton(
                tooltip: 'الإعدادات',
                icon: const Icon(Icons.settings_outlined),
                onPressed: () {}, // wired to settings in router update
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              centerTitle: true,
              titlePadding: const EdgeInsets.only(bottom: 14),
              title: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, color: AppColors.orangeAccent, size: 22),
                  const SizedBox(width: 8),
                  Text(roleTitle, style: AppTypography.appBarTitle),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _RoleBadgeCard(
                    roleSubtitle: roleSubtitle,
                    name: auth.currentUser?.name,
                  ),
                  const SizedBox(height: 16),
                  child,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoleBadgeCard extends StatelessWidget {
  const _RoleBadgeCard({required this.roleSubtitle, this.name});

  final String roleSubtitle;
  final String? name;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: AppColors.cardGradient,
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: AppColors.orangeAccent.withValues(alpha: .15),
            child: Icon(Icons.circle, color: AppColors.orangeAccent, size: 12),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name ?? 'مستخدم طلباتك',
                  style: AppTypography.titleSmall,
                ),
                const SizedBox(height: 2),
                Text(roleSubtitle, style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Shared profile section reused by every hub (satisfies the unified
/// profile/settings requirement in U1 — full profile screen is embedded
/// when [showProfile] is true).
class HubProfileSection extends StatelessWidget {
  const HubProfileSection({super.key, this.showProfile = false});

  final bool showProfile;

  @override
  Widget build(BuildContext context) {
    if (!showProfile) return SizedBox.shrink();
    return ProfileScreen(isNested: true);
  }
}
