import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:core/core.dart';
import 'package:core/data/data.dart';

class AccountPreferencesSection extends ConsumerWidget {
  const AccountPreferencesSection({
    super.key,
    this.onEditProfileTap,
    this.onNotificationsTap,
    this.onCertificatesTap,
    this.onLogoutTap,
    this.onDeleteAccountTap,
  });

  final VoidCallback? onEditProfileTap;
  final VoidCallback? onNotificationsTap;
  final VoidCallback? onCertificatesTap;
  final VoidCallback? onLogoutTap;
  final VoidCallback? onDeleteAccountTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final design = Design.of(context);
    final l10n = L10n.of(context);
    final settings = ref.watch(instituteSettingsProvider);
    final allowProfileEdit = settings?.allowProfileEdit ?? false;
    final allowSignup = settings?.allowSignup ?? false;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: design.spacing.md),
          child: AppText.title(
            l10n.profileAccountSettingsTitle,
            color: design.colors.textPrimary,
          ),
        ),
        SizedBox(height: design.spacing.md),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: design.spacing.md),
          child: AppCard(
            showShadow: true,
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                if (allowProfileEdit) ...[
                  _PreferenceItem(
                    icon: LucideIcons.user,
                    label: l10n.profileEditProfile,
                    iconColor: design.colors.accent2,
                    onTap: onEditProfileTap ?? () {},
                  ),
                  _Divider(),
                ],
                _PreferenceItem(
                  icon: LucideIcons.bell,
                  label: l10n.profileNotifications,
                  iconColor: design.colors.rank1,
                  onTap: onNotificationsTap ?? () {},
                ),
                _Divider(),
                if (AppConfig.showCertificate) ...[
                  _PreferenceItem(
                    icon: LucideIcons.download,
                    label: l10n.profileCertificates,
                    iconColor: design.colors.success,
                    onTap: onCertificatesTap ?? () {},
                  ),
                  _Divider(),
                ],
                _PreferenceItem(
                  icon: LucideIcons.logOut,
                  label: l10n.profileLogout,
                  iconColor: design.colors.error,
                  labelColor: design.colors.error,
                  onTap: onLogoutTap ?? () {},
                ),
              ],
            ),
          ),
        ),
        if (allowSignup) ...[
          SizedBox(height: design.spacing.md),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: design.spacing.md),
            child: AppCard(
              showShadow: true,
              padding: EdgeInsets.zero,
              child: _PreferenceItem(
                icon: LucideIcons.trash2,
                label: l10n.deleteAccount,
                iconColor: design.colors.error,
                labelColor: design.colors.error,
                onTap: onDeleteAccountTap ?? () {},
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _PreferenceItem extends StatelessWidget {
  const _PreferenceItem({
    required this.icon,
    required this.label,
    required this.iconColor,
    this.labelColor,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color iconColor;
  final Color? labelColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);

    return AppSemantics.button(
      label: label,
      onTap: onTap,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: design.spacing.md,
            vertical: design.spacing.md,
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(design.radius.md),
                ),
                child: Icon(icon, color: iconColor, size: design.iconSize.md),
              ),
              SizedBox(width: design.spacing.md),
              Expanded(
                child: AppText.labelBold(
                  label,
                  color: labelColor ?? design.colors.textPrimary,
                ),
              ),
              Icon(
                LucideIcons.chevronRight,
                size: design.iconSize.md,
                color: design.colors.textTertiary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    return Container(height: 1, color: design.colors.divider);
  }
}
