import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/app_router.dart';
import '../../../../app/dependency_injection.dart';
import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/components/app_loader.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../bloc/privacy_bloc.dart';
import '../bloc/privacy_event.dart';
import '../bloc/privacy_state.dart';
import '../dialogs/change_password_dialog.dart';

class SettingsPage extends StatelessWidget {
  final PrivacyBloc? bloc;

  const SettingsPage({super.key, this.bloc});

  @override
  Widget build(BuildContext context) {
    if (bloc != null) {
      return BlocProvider<PrivacyBloc>.value(
        value: bloc!,
        child: const _SettingsBody(),
      );
    }
    return BlocProvider<PrivacyBloc>(
      create: (_) => DependencyInjection.get<PrivacyBloc>(),
      child: const _SettingsBody(),
    );
  }
}

class _SettingsBody extends StatefulWidget {
  const _SettingsBody();

  @override
  State<_SettingsBody> createState() => _SettingsBodyState();
}

class _SettingsBodyState extends State<_SettingsBody> {
  @override
  void initState() {
    super.initState();
    context.read<PrivacyBloc>().add(const PrivacyLoadRequested());
  }

  void _showNotificationSettings(BuildContext context, PrivacyState state) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => BlocProvider.value(
        value: context.read<PrivacyBloc>(),
        child: Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Notification Preferences',
                style: AppTypography.titleMedium.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Email Notifications'),
                subtitle: const Text(
                  'Job matches, shift requests and account notices',
                ),
                value:
                    state.notificationPreferences?.isEnabled('email_enabled') ??
                    true,
                onChanged: (val) {
                  context.read<PrivacyBloc>().add(
                    NotificationPreferenceToggled(
                      key: 'email_enabled',
                      value: val,
                    ),
                  );
                  Navigator.of(ctx).pop();
                },
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Push Notifications'),
                subtitle: const Text(
                  'Urgent shifts, messages and connection requests',
                ),
                value:
                    state.notificationPreferences?.isEnabled('push_enabled') ??
                    true,
                onChanged: (val) {
                  context.read<PrivacyBloc>().add(
                    NotificationPreferenceToggled(
                      key: 'push_enabled',
                      value: val,
                    ),
                  );
                  Navigator.of(ctx).pop();
                },
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('SMS Urgent Alerts'),
                subtitle: const Text(
                  'Critical short-notice hospital shift callouts',
                ),
                value:
                    state.notificationPreferences?.isEnabled(
                      'sms_enabled',
                      defaultValue: false,
                    ) ??
                    false,
                onChanged: (val) {
                  context.read<PrivacyBloc>().add(
                    NotificationPreferenceToggled(
                      key: 'sms_enabled',
                      value: val,
                    ),
                  );
                  Navigator.of(ctx).pop();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showBlockedUsers(BuildContext context, PrivacyState state) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => BlocProvider.value(
        value: context.read<PrivacyBloc>(),
        child: Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Blocked Users (${state.blockedUsers.length})',
                style: AppTypography.titleMedium.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              if (state.blockedUsers.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Text(
                      'You have not blocked any accounts',
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                )
              else
                ...state.blockedUsers.map(
                  (u) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(u.name),
                    subtitle: u.headline != null ? Text(u.headline!) : null,
                    trailing: TextButton(
                      child: const Text('Unblock'),
                      onPressed: () {
                        context.read<PrivacyBloc>().add(
                          UserUnblockRequested(u.userId),
                        );
                        Navigator.of(ctx).pop();
                      },
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmDeleteAccount(BuildContext context) {
    showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(
          'Delete Account Permanently?',
          style: TextStyle(color: AppColors.error),
        ),
        content: const Text(
          'This action is irreversible. All your profile data, applications, and verified credential links will be permanently deleted from DocConnect Pro.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              context.read<PrivacyBloc>().add(const DeleteAccountRequested());
            },
            child: const Text(
              'Confirm Delete',
              style: TextStyle(
                color: AppColors.error,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmSignOut(BuildContext context) {
    showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign out'),
        content: const Text(
          'Are you sure you want to sign out of DocConnect Pro?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              context.read<AuthBloc>().signOut();
            },
            child: const Text(
              'Sign Out',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Settings & Security')),
      body: BlocConsumer<PrivacyBloc, PrivacyState>(
        listener: (context, state) {
          if (state.status == PrivacyStatus.accountDeleted) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                const SnackBar(content: Text('Account deleted. Signing out…')),
              );
            context.read<AuthBloc>().signOut();
          } else if (state.status == PrivacyStatus.success &&
              state.message != null) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(state.message!)));
          } else if (state.status == PrivacyStatus.failure &&
              state.failure != null) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(state.failure!.message),
                  backgroundColor: AppColors.error,
                ),
              );
          }
        },
        builder: (context, state) {
          if (state.isLoading) {
            return const AppLoader(label: 'Loading settings…');
          }

          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              _SettingsGroup(
                title: 'Privacy & Visibility',
                children: [
                  _SettingsTile(
                    icon: Icons.lock_outline_rounded,
                    title: 'Profile & Career Visibility',
                    subtitle:
                        'Choose who can view your medical profile and availability',
                    onTap: () => context.push(AppRouter.privacyRoute),
                  ),
                  _SettingsTile(
                    icon: Icons.notifications_none_rounded,
                    title: 'Notification Preferences',
                    subtitle: 'Email, push and SMS channels',
                    onTap: () => _showNotificationSettings(context, state),
                  ),
                  _SettingsTile(
                    icon: Icons.block_rounded,
                    title: 'Blocked Users',
                    subtitle: '${state.blockedUsers.length} accounts blocked',
                    onTap: () => _showBlockedUsers(context, state),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              _SettingsGroup(
                title: 'Account Security',
                children: [
                  _SettingsTile(
                    icon: Icons.key_rounded,
                    title: 'Change Password',
                    subtitle: 'Update your account access password',
                    onTap: () => ChangePasswordDialog.show(context),
                  ),
                  _SettingsTile(
                    icon: Icons.security_rounded,
                    title: 'Two-Factor Authentication (2FA)',
                    subtitle: state.isMfaEnabled
                        ? 'Active and protecting your account'
                        : 'Recommended for healthcare accounts',
                    trailing: state.isMfaEnabled
                        ? Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.success.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Text(
                              'ENABLED',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: AppColors.success,
                              ),
                            ),
                          )
                        : null,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            '2FA configuration is managed via medical portal.',
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              _SettingsGroup(
                title: 'Data & Privacy',
                children: [
                  _SettingsTile(
                    icon: Icons.delete_forever_rounded,
                    title: 'Delete Account',
                    subtitle:
                        'Permanently remove your doctor account and all credentials',
                    iconColor: AppColors.error,
                    titleColor: AppColors.error,
                    onTap: () => _confirmDeleteAccount(context),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              _SettingsGroup(
                title: 'Support',
                children: [
                  _SettingsTile(
                    icon: Icons.help_outline_rounded,
                    title: 'Help Center',
                    subtitle: 'FAQs, verification guides and support',
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Help Center: Contact support@docconnect.pro',
                          ),
                        ),
                      );
                    },
                  ),
                  _SettingsTile(
                    icon: Icons.logout_rounded,
                    title: 'Sign Out',
                    iconColor: AppColors.error,
                    titleColor: AppColors.error,
                    onTap: () => _confirmSignOut(context),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SettingsGroup({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.xs,
            ),
            child: Text(
              title,
              style: AppTypography.bodySmall.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          ...children,
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Color? iconColor;
  final Color? titleColor;
  final Widget? trailing;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.iconColor,
    this.titleColor,
    this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: iconColor ?? AppColors.primary, size: 22),
      title: Text(
        title,
        style: AppTypography.bodyMedium.copyWith(
          fontWeight: FontWeight.w600,
          color: titleColor ?? AppColors.textPrimary,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle!,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            )
          : null,
      trailing:
          trailing ??
          const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.textSecondary,
            size: 20,
          ),
      onTap: onTap,
    );
  }
}
