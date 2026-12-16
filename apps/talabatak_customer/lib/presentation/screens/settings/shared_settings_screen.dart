import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:talabatak_customer/core/constants/app_constants.dart';
import 'package:talabatak_customer/core/constants/route_constants.dart';
import 'package:talabatak_customer/core/theme/app_colors.dart';
import 'package:talabatak_customer/core/theme/app_typography.dart';
import 'package:talabatak_customer/core/theme/theme_controller.dart';
import 'package:talabatak_customer/core/widgets/talabatk_logo.dart';
import 'package:talabatak_customer/presentation/providers/auth_provider.dart';
import 'package:talabatak_customer/presentation/widgets/buttons/app_button.dart';
import 'package:talabatak_customer/presentation/widgets/cards/glass_card.dart';

/// Shared account settings for every role (Unified App — U1).
///
/// Sections:
///  • Role identity card (with the resolved role badge)
///  • Appearance theme light/dark switch
///  • Security send a password-reset email (Spark-friendly)
///  • Profile editing shortcut
///  • Session sign-out
class SharedSettingsScreen extends StatelessWidget {
  const SharedSettingsScreen({super.key});

  static String _roleLabel(String? role) => switch (role) {
        AppConstants.roleAdmin => 'مدير النظام',
        AppConstants.roleMerchant || AppConstants.roleStore => 'صاحب محل',
        AppConstants.roleDriver => 'سائق توصيل',
        _ => 'عميل',
      };

  static IconData _roleIcon(String? role) => switch (role) {
        AppConstants.roleAdmin => Icons.admin_panel_settings_outlined,
        AppConstants.roleMerchant || AppConstants.roleStore => Icons.storefront_outlined,
        AppConstants.roleDriver => Icons.delivery_dining_outlined,
        _ => Icons.person_outline_rounded,
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات والحساب')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 4),
          Center(child: TalabatkLogo(fontSize: 34, showLatin: true)),
          const SizedBox(height: 24),

          // ─── Account & Role ──────────────────────────────────────
          _SectionHeader('الحساب'),
          const SizedBox(height: 12),
          Consumer<AuthProvider>(
            builder: (context, auth, _) {
              final user = auth.currentUser;
              final role = auth.userRole;
              return GlassCard(
                child: Column(
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor:
                              AppColors.orangeAccent.withValues(alpha: .12),
                          child: Icon(_roleIcon(role),
                              color: AppColors.orangeAccent, size: 26),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user?.name ?? 'مستخدم طلباتك',
                                style: AppTypography.titleSmall,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                user?.email ?? '',
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        _RoleChip(label: _roleLabel(role)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    AppButton(
                      label: 'تعديل الملف الشخصي',
                      variant: AppButtonVariant.outline,
                      height: 48,
                      onPressed: () => context.go(RouteConstants.profile),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 24),

          // ─── Appearance ──────────────────────────────────────────
          _SectionHeader('المظهر'),
          const SizedBox(height: 12),
          GlassCard(
            child: AnimatedBuilder(
              animation: ThemeController.instance,
              builder: (context, _) {
                final mode = ThemeController.instance.mode;
                return Column(
                  children: [
                    _ThemeOption(
                      icon: Icons.dark_mode_outlined,
                      title: 'داكن (الافتراضي)',
                      selected: mode == ThemeMode.dark,
                      onTap: () => ThemeController.instance
                          .setMode(ThemeMode.dark),
                    ),
                    _ThemeOption(
                      icon: Icons.light_mode_outlined,
                      title: 'هادئ فاتح',
                      selected: mode == ThemeMode.light,
                      onTap: () => ThemeController.instance
                          .setMode(ThemeMode.light),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 24),

          // ─── Security ────────────────────────────────────────────
          _SectionHeader('الأمان'),
          const SizedBox(height: 12),
          GlassCard(
            child: Column(
              children: [
                _MenuTile(
                  icon: Icons.key_outlined,
                  title: 'تغيير كلمة المرور',
                  subtitle: 'أرسل رابط إعادة التعيين إلى بريدك',
                  onTap: () async {
                    final auth = context.read<AuthProvider>();
                    final email = auth.currentUser?.email;
                    if (email == null || email.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text('لا يوجد بريد إلكتروني في حسابك'),
                      ));
                      return;
                    }
                    final ok =
                        await auth.sendPasswordResetEmail(email);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(ok
                          ? 'تم إرسال رابط إعادة التعيين ✓'
                          : 'فشل الإرسال، حاول لاحقاً'),
                    ));
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // ─── About & Session ─────────────────────────────────────
          _SectionHeader('عن التطبيق'),
          const SizedBox(height: 12),
          GlassCard(
            child: Column(
              children: [
                _MenuTile(
                  icon: Icons.info_outline,
                  title: 'الإصدار',
                  subtitle: AppConstants.appVersion,
                  showChevron: false,
                ),
                _MenuTile(
                  icon: Icons.logout,
                  title: 'تسجيل الخروج',
                  titleColor: AppColors.error,
                  iconColor: AppColors.error,
                  subtitle: null,
                  onTap: () async {
                    final confirmed = await _confirm(
                      context,
                      'تسجيل الخروج؟',
                      'سيتم إنهاء جلستك الحالية.',
                    );
                    if (confirmed != true) return;
                    if (!context.mounted) return;
                    await context.read<AuthProvider>().signOut();
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          Center(
            child: Text(
              'جميع الحقوق محفوظة © طلباتك 2026',
              style: AppTypography.caption.copyWith(
                color: AppColors.textTertiary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<bool?> _confirm(BuildContext context, String title, String body) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('تأكيد'),
          ),
        ],
      ),
    );
  }
}

// ─── Private building blocks ─────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 4, height: 16,
          decoration: BoxDecoration(
            color: AppColors.orangeAccent,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        Text(title, style: AppTypography.titleSmall),
      ],
    );
  }
}

class _RoleChip extends StatelessWidget {
  const _RoleChip({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: AppColors.electricBlue.withValues(alpha: .12),
        border: Border.all(color: AppColors.electricBlue.withValues(alpha: .35)),
      ),
      child: Text(
        label,
        style: AppTypography.labelSmall.copyWith(
          color: AppColors.electricBlue,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _ThemeOption extends StatelessWidget {
  const _ThemeOption({
    required this.icon,
    required this.title,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon,
          color: selected ? AppColors.electricBlue : null),
      title: Text(title),
      trailing: selected
          ? const Icon(Icons.check_circle_outline,
              color: AppColors.electricBlue)
          : const Icon(Icons.circle_outlined, color: AppColors.textTertiary),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.showChevron = true,
    this.titleColor,
    this.iconColor,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final bool showChevron;
  final Color? titleColor;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: iconColor),
      title: Text(
        title,
        style: AppTypography.titleSmall.copyWith(color: titleColor),
      ),
      subtitle: subtitle == null
          ? null
          : Text(subtitle!,
              style: AppTypography.bodySmall
                  .copyWith(color: AppColors.textSecondary)),
      trailing:
          showChevron ? const Icon(Icons.chevron_left, color: AppColors.textTertiary) : null,
    );
  }
}
