import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/app_router.dart';
import '../../../../core/models/user_model.dart';
import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/components/doctor_avatar.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import '../../../hospital/presentation/bloc/hospital_bloc.dart';
import '../../../professional_identity/presentation/bloc/doctor_profile_bloc.dart';

/// Clean top app bar for DocConnect Pro home feed.
///
/// Features Doctor Avatar (navigates to Profile), DocConnect Pro branding,
/// and live action buttons (Search, Notifications, Messaging) with verified
/// telemetry counters from HomeBloc. Strictly complies with the DocConnect Pro
/// design system: #0066FF primary, #FFFFFF surface, #E4EAF2 border, zero gradients.
class DocConnectHeader extends StatelessWidget implements PreferredSizeWidget {
  final UserModel? currentUser;
  final int unreadNotifications;
  final int unreadMessages;
  final VoidCallback? onAvatarTap;
  final VoidCallback? onSearchTap;
  final VoidCallback? onNotificationsTap;
  final VoidCallback? onMessagesTap;

  const DocConnectHeader({
    super.key,
    this.currentUser,
    this.unreadNotifications = 0,
    this.unreadMessages = 0,
    this.onAvatarTap,
    this.onSearchTap,
    this.onNotificationsTap,
    this.onMessagesTap,
  });

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context) {
    final hospital = context.watch<HospitalBloc?>()?.state.profile;
    final firstName = hospital?.name ?? currentUser?.firstName ?? 'Doctor';
    final lastName = hospital != null ? '' : currentUser?.lastName;
    final profilePhoto = context
        .watch<DoctorProfileBloc?>()
        ?.state
        .profile
        ?.photoFileId;
    final photoUrl = profilePhoto ?? currentUser?.profileImage;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border, width: 1.0)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          child: Row(
            children: [
              // ── Profile Avatar (Left) ──────────────────────────────────
              GestureDetector(
                onTap:
                    onAvatarTap ??
                    () {
                      if (hospital == null) {
                        context.push(AppRouter.profileRoute);
                      }
                    },
                child: hospital != null
                    ? Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withAlpha(25),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.primary,
                            width: 1.5,
                          ),
                        ),
                        child: const Icon(
                          Icons.local_hospital_rounded,
                          color: AppColors.primary,
                          size: 20,
                        ),
                      )
                    : DoctorAvatar(
                        photoUrl: photoUrl,
                        firstName: firstName,
                        lastName: lastName,
                        size: 38,
                      ),
              ),
              const SizedBox(width: AppSpacing.sm),

              // ── DocConnect Pro Title & Subtitle ─────────────────────────
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'DocConnect ',
                          style: AppTypography.titleMedium.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: AppTypography.wBold,
                            fontSize: 18,
                            letterSpacing: -0.3,
                          ),
                        ),
                        Text(
                          'Pro',
                          style: AppTypography.titleMedium.copyWith(
                            color: AppColors.primary,
                            fontWeight: AppTypography.wBold,
                            fontSize: 18,
                            letterSpacing: -0.3,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      'Doctors Network',
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                        fontWeight: AppTypography.wMedium,
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
              ),

              // ── Action Buttons ──────────────────────────────────────────
              // 1. Search Icon
              _HeaderIconButton(
                icon: Icons.search_rounded,
                tooltip: 'Search doctors & network',
                onTap:
                    onSearchTap ??
                    () {
                      context.push(AppRouter.doctorNetworkRoute);
                    },
              ),

              const SizedBox(width: AppSpacing.xxs),

              // 2. Notifications Bell with Live Badge
              _HeaderIconButton(
                icon: Icons.notifications_none_rounded,
                tooltip: 'Notifications',
                badgeCount: unreadNotifications,
                onTap:
                    onNotificationsTap ??
                    () {
                      context.push(AppRouter.notificationsRoute);
                    },
              ),

              const SizedBox(width: AppSpacing.xxs),

              // 3. Messages Chat with Live Badge
              _HeaderIconButton(
                icon: Icons.chat_bubble_outline_rounded,
                tooltip: 'Messages',
                badgeCount: unreadMessages,
                onTap:
                    onMessagesTap ??
                    () {
                      context.push(AppRouter.messagesRoute);
                    },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final int badgeCount;
  final VoidCallback onTap;

  const _HeaderIconButton({
    required this.icon,
    required this.tooltip,
    this.badgeCount = 0,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          width: 38,
          height: 38,
          alignment: Alignment.center,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(icon, size: 22, color: AppColors.textPrimary),
              if (badgeCount > 0)
                Positioned(
                  top: -4,
                  right: -6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.error,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    child: Center(
                      child: Text(
                        badgeCount > 99 ? '99+' : '$badgeCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          height: 1.0,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
