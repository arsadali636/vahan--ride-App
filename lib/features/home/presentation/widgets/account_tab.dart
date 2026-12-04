import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/app_router.dart';
import '../../../../app/dependency_injection.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/models/user_model.dart';
import '../../../../design_system/components/app_card.dart';
import '../../../../design_system/components/button_shell.dart';
import '../../../../design_system/components/doctor_avatar.dart';
import '../../../../design_system/components/outline_button.dart';
import '../../../../design_system/components/status_chip.dart';
import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/radius/app_radius.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../feed/presentation/bloc/feed_bloc.dart';
import '../../../feed/presentation/bloc/feed_event.dart';
import '../../../availability/presentation/dialogs/create_shift_requirement_dialog.dart';
import '../../../hospital/presentation/bloc/hospital_bloc.dart';
import '../../../professional_identity/domain/entities/doctor_profile.dart';
import '../../../professional_identity/presentation/bloc/doctor_profile_bloc.dart';
import '../../../professional_identity/presentation/bloc/doctor_profile_event.dart';
import '../../../professional_identity/presentation/bloc/doctor_profile_state.dart';
import '../../../professional_identity/presentation/utils/specialty_resolver.dart';
import 'post_composer_sheet.dart';

/// Doctor Profile Dashboard (Account Tab).
///
/// Implements the complete LinkedIn-style medical networking dashboard
/// adhering to the DocConnect Pro design system: #0066FF primary, #FFFFFF cards,
/// #E4EAF2 borders, and zero gradients.
class AccountTab extends StatelessWidget {
  const AccountTab({super.key});

  @override
  Widget build(BuildContext context) {
    if (context.readOrNull<DoctorProfileBloc>() != null) {
      return const _AccountTabContent();
    }
    if (DependencyInjection.isRegistered<DoctorProfileBloc>()) {
      return BlocProvider<DoctorProfileBloc>.value(
        value: DependencyInjection.get<DoctorProfileBloc>()
          ..add(const DoctorProfileLoadRequested()),
        child: const _AccountTabContent(),
      );
    }
    return const _AccountTabContent();
  }
}

class _AccountTabContent extends StatelessWidget {
  const _AccountTabContent();

  void _showCompletionBreakdown(
    BuildContext context,
    DoctorProfileState? state,
  ) {
    final profile = state?.profile;
    final hasBasic =
        profile != null &&
        profile.firstName.isNotEmpty &&
        profile.lastName.isNotEmpty;
    final hasHeadline =
        profile != null &&
        profile.headline != null &&
        profile.headline!.trim().isNotEmpty &&
        profile.about != null &&
        profile.about!.trim().isNotEmpty;
    final hasQual = (state?.qualifications.isNotEmpty ?? false);
    final hasReg = (state?.registrations.isNotEmpty ?? false);
    final hasExp = (state?.experiences.isNotEmpty ?? false);
    final hasAffil = (state?.affiliations.isNotEmpty ?? false);
    final hasSpec =
        profile != null &&
        profile.primarySpecializationId != null &&
        profile.primarySpecializationId!.isNotEmpty;
    final hasInterests = (profile?.clinicalInterests.isNotEmpty ?? false);
    final hasLang = profile != null && profile.languages.isNotEmpty;
    final hasAvailability =
        profile != null &&
        (profile.openToOpportunities ||
            (profile.careerPreferences != null &&
                profile.careerPreferences!.isNotEmpty) ||
            profile.verificationStatus.name.toLowerCase() != 'unverified' ||
            (profile.headline != null && profile.headline!.isNotEmpty));

    final criteria = [
      ('Basic Information', '15%', hasBasic),
      ('Headline & About', '10%', hasHeadline),
      ('Qualifications', '15%', hasQual),
      ('Medical Registration', '15%', hasReg),
      ('Experience', '15%', hasExp),
      ('Hospital Affiliations', '10%', hasAffil),
      ('Specialization & Clinical Interests', '10%', hasSpec || hasInterests),
      ('Languages', '5%', hasLang),
      ('Availability & Professional Status', '5%', hasAvailability),
    ];

    final percentage = state?.completionPercentage ?? (hasBasic ? 50 : 0);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: SafeArea(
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
                    borderRadius: AppRadius.borderCircular,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 52,
                        height: 52,
                        child: CircularProgressIndicator(
                          value: percentage / 100.0,
                          strokeWidth: 4,
                          backgroundColor: AppColors.border,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.primary,
                          ),
                        ),
                      ),
                      Text(
                        '$percentage%',
                        style: AppTypography.titleMedium.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Profile Completion Breakdown',
                          style: AppTypography.titleLarge,
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          'A complete profile increases verification speed and job matches.',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              const Divider(height: 1),
              const SizedBox(height: AppSpacing.sm),
              for (final item in criteria)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                  child: Row(
                    children: [
                      Icon(
                        item.$3
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        color: item.$3
                            ? AppColors.success
                            : AppColors.textSecondary,
                        size: 20,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          item.$1,
                          style: AppTypography.bodyMedium.copyWith(
                            fontWeight: item.$3
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                      Text(
                        item.$2,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: AppSpacing.lg),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: AppRadius.borderMd,
                    ),
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.md,
                    ),
                  ),
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    context.push(AppRouter.editProfileRoute);
                  },
                  child: const Text('Complete Missing Sections'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openPostComposer(BuildContext context) {
    final feedBloc = context.readOrNull<FeedBloc>();
    final user = context.readOrNull<AuthBloc>()?.state is AuthAuthenticated
        ? (context.readOrNull<AuthBloc>()!.state as AuthAuthenticated).user
        : null;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalContext) => feedBloc != null
          ? BlocProvider<FeedBloc>.value(
              value: feedBloc,
              child: PostComposerSheet(
                feedBloc: feedBloc,
                onPostCreated: () {
                  feedBloc.add(FeedRefreshRequested(userId: user?.id));
                },
              ),
            )
          : PostComposerSheet(
              onPostCreated: () {
                feedBloc?.add(FeedRefreshRequested(userId: user?.id));
              },
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.select<AuthBloc, UserModel?>((bloc) {
      final state = bloc.state;
      return state is AuthAuthenticated ? state.user : null;
    });

    final hospitalState = context.watch<HospitalBloc?>()?.state;
    if (hospitalState != null && hospitalState.profile != null) {
      return _HospitalAccountView(
        state: hospitalState,
        onSignOut: () => context.read<AuthBloc>().signOut(),
      );
    }

    final profileState = context.watch<DoctorProfileBloc?>()?.state;
    final profile = profileState?.profile;
    final completionPct =
        profileState?.completionPercentage ?? (profile != null ? 80 : 50);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('My Account'),
        actions: [
          IconButton(
            tooltip: 'Find Doctors & Network',
            icon: const Icon(Icons.search_rounded),
            onPressed: () => context.go(AppRouter.doctorNetworkRoute),
          ),
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(AppRouter.settingsRoute),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          if (context.mounted &&
              DependencyInjection.isRegistered<DoctorProfileBloc>()) {
            context.read<DoctorProfileBloc>().add(
              const DoctorProfileRefreshRequested(),
            );
          }
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.sm,
            horizontal: AppSpacing.md,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. HERO DOCTOR PROFILE CARD
              _HeroProfileCard(
                user: user,
                profile: profile,
                affiliations: profileState?.affiliations ?? const [],
                onTap: () => context.push(AppRouter.profileRoute),
                onEdit: () => context.push(AppRouter.editProfileRoute),
              ),
              const SizedBox(height: AppSpacing.sm),

              // 2. PROFILE COMPLETION CARD
              _ProfileCompletionCard(
                percentage: completionPct,
                onTap: () => _showCompletionBreakdown(context, profileState),
              ),
              const SizedBox(height: AppSpacing.md),

              // 3. QUICK ACTIONS ROW
              _QuickActionsRow(
                onCreatePost: () => _openPostComposer(context),
                onAvailability: () => context.push(AppRouter.availabilityRoute),
                onApplications: () => context.push(AppRouter.applicationsRoute),
                onShiftRequests: () =>
                    context.push(AppRouter.availabilityRoute),
              ),
              const SizedBox(height: AppSpacing.md),

              // 5. PROFILE NAVIGATION (ALL SECTIONS)
              _ProfileNavigationGroup(
                onSignOut: () => context.read<AuthBloc>().signOut(),
              ),
              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ),
    );
  }
}

/// Hero Profile Card matching visual design.
class _HeroProfileCard extends StatelessWidget {
  final UserModel? user;
  final DoctorProfile? profile;
  final List<dynamic> affiliations;
  final VoidCallback onTap;
  final VoidCallback onEdit;

  const _HeroProfileCard({
    required this.user,
    required this.profile,
    required this.affiliations,
    required this.onTap,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final firstName = profile?.firstName ?? user?.firstName ?? 'Doctor';
    final lastName = profile?.lastName ?? user?.lastName ?? '';
    final fullName = '$firstName $lastName'.trim();
    final headline = profile?.headline ?? user?.professionalHeadline;
    final specialization = resolveSpecialty(
      profile?.primarySpecializationId ?? user?.qualification,
      headline: headline,
      clinicalInterests: profile?.clinicalInterests,
    );
    final location = profile?.professionalLocation?.label;
    final isVerified =
        profile?.isVerified ?? (user?.verificationStatus != null);
    final isOpenToLocum = profile?.openToOpportunities ?? true;
    final experienceYears = profile?.experienceYears ?? 0;

    final hospital = affiliations.isNotEmpty
        ? (affiliations.first as dynamic).hospitalName as String?
        : null;

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.borderXl,
      child: AppCard(
        hasShadow: true,
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DoctorAvatar(
                  photoUrl: profile?.photoFileId ?? user?.profileImage,
                  firstName: firstName,
                  lastName: lastName,
                  size: 72,
                  verified: isVerified,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              fullName.startsWith('Dr.')
                                  ? fullName
                                  : 'Dr. $fullName',
                              style: AppTypography.titleLarge.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (isVerified)
                            const Icon(
                              Icons.verified,
                              color: AppColors.primary,
                              size: 18,
                            ),
                        ],
                      ),
                      if (specialization.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          specialization,
                          style: AppTypography.bodyMedium.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      if (experienceYears > 0 ||
                          hospital != null ||
                          (location != null && location.isNotEmpty)) ...[
                        const SizedBox(height: AppSpacing.xxs),
                        Row(
                          children: [
                            if (experienceYears > 0) ...[
                              const Icon(
                                Icons.workspace_premium_outlined,
                                size: 14,
                                color: AppColors.textSecondary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${experienceYears.toInt()} yrs exp',
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              if (hospital != null ||
                                  (location != null && location.isNotEmpty))
                                Text(
                                  ' • ',
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                            ],
                            if (hospital != null) ...[
                              const Icon(
                                Icons.local_hospital_outlined,
                                size: 14,
                                color: AppColors.textSecondary,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  hospital,
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ] else if (location != null &&
                                location.isNotEmpty) ...[
                              const Icon(
                                Icons.location_on_outlined,
                                size: 14,
                                color: AppColors.textSecondary,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  location,
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                isOpenToLocum
                    ? const StatusChip(
                        label: 'Available for Locum',
                        tone: AppStatusTone.success,
                        icon: Icons.check_circle_outline,
                      )
                    : const StatusChip(
                        label: 'Unavailable',
                        tone: AppStatusTone.neutral,
                      ),
                OutlineButton(
                  label: 'Edit Profile',
                  icon: Icons.edit_outlined,
                  size: AppButtonSize.small,
                  onPressed: onEdit,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Profile Completion Card.
class _ProfileCompletionCard extends StatelessWidget {
  final int percentage;
  final VoidCallback onTap;

  const _ProfileCompletionCard({required this.percentage, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.borderLg,
      child: AppCard(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 48,
                  height: 48,
                  child: CircularProgressIndicator(
                    value: percentage / 100.0,
                    strokeWidth: 4,
                    backgroundColor: AppColors.border,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppColors.primary,
                    ),
                  ),
                ),
                Text(
                  '$percentage%',
                  style: AppTypography.titleSmall.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Profile Completion', style: AppTypography.titleMedium),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    'Complete your profile to get better opportunities',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

/// Quick Actions Row with 4 action buttons.
class _QuickActionsRow extends StatelessWidget {
  final VoidCallback onCreatePost;
  final VoidCallback onAvailability;
  final VoidCallback onApplications;
  final VoidCallback onShiftRequests;

  const _QuickActionsRow({
    required this.onCreatePost,
    required this.onAvailability,
    required this.onApplications,
    required this.onShiftRequests,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          child: Text('Quick Actions', style: AppTypography.titleMedium),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: _QuickActionButton(
                icon: Icons.edit_note_rounded,
                label: 'Create\nPost',
                iconColor: AppColors.primary,
                bgColor: AppColors.surfaceMuted,
                onTap: onCreatePost,
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: _QuickActionButton(
                icon: Icons.calendar_month_outlined,
                label: 'My\nAvailability',
                iconColor: const Color(0xFF059669),
                bgColor: const Color(0xFFE8F5E9),
                onTap: onAvailability,
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: _QuickActionButton(
                icon: Icons.work_outline_rounded,
                label: 'Job\nApplications',
                iconColor: const Color(0xFFD97706),
                bgColor: const Color(0xFFFFFBEB),
                onTap: onApplications,
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: _QuickActionButton(
                icon: Icons.schedule_rounded,
                label: 'Shift\nRequests',
                iconColor: const Color(0xFF7C3AED),
                bgColor: const Color(0xFFF3E8FF),
                onTap: onShiftRequests,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color iconColor;
  final Color bgColor;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.iconColor,
    required this.bgColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.borderMd,
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.sm,
          horizontal: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.borderMd,
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              label,
              textAlign: TextAlign.center,
              style: AppTypography.bodySmall.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Profile Navigation (All Sections) list.
class _ProfileNavigationGroup extends StatelessWidget {
  final VoidCallback onSignOut;

  const _ProfileNavigationGroup({required this.onSignOut});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          child: Text(
            'Profile Navigation (All Sections)',
            style: AppTypography.titleMedium,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              _NavTile(
                icon: Icons.event_available_outlined,
                title: 'Career & Availability',
                subtitle: 'Status, Availability, Shift Requests, Applications',
                onTap: () => context.push(AppRouter.availabilityRoute),
              ),
              const Divider(height: 1),
              _NavTile(
                icon: Icons.badge_outlined,
                title: 'Professional Identity',
                subtitle:
                    'Qualifications, Experience, Affiliations, Verification',
                onTap: () => context.push(AppRouter.profileRoute),
              ),
              const Divider(height: 1),
              _NavTile(
                icon: Icons.school_outlined,
                title: 'CME & Certifications',
                subtitle: 'Credits, Medical Workshops & Certifications',
                onTap: () => context.push(AppRouter.cmeRoute),
              ),
              const Divider(height: 1),
              _NavTile(
                icon: Icons.people_outline_rounded,
                title: 'My Network & Activity',
                subtitle: 'Posts, Doctors, Connections & Saved',
                onTap: () => context.go(AppRouter.doctorNetworkRoute),
              ),
              const Divider(height: 1),
              _NavTile(
                icon: Icons.privacy_tip_outlined,
                title: 'Account & Privacy',
                subtitle: 'Privacy, Notifications, Security, Blocked Users',
                onTap: () => context.push(AppRouter.settingsRoute),
              ),
              const Divider(height: 1),
              _NavTile(
                icon: Icons.help_outline_rounded,
                title: 'Support',
                subtitle: 'Help Center, Report an Issue, Contact Support',
                onTap: () {
                  showDialog<void>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('DocConnect Pro Support'),
                      content: const Text(
                        'For support, inquiries or reporting an issue, please contact support@docconnect.pro or visit https://docconnect.pro/help.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(),
                          child: const Text('Close'),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const Divider(height: 1),
              _NavTile(
                icon: Icons.logout_rounded,
                title: 'Sign out',
                subtitle: 'Securely sign out of your account',
                isDestructive: true,
                onTap: onSignOut,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _NavTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool isDestructive;

  const _NavTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final titleColor = isDestructive ? AppColors.error : AppColors.textPrimary;
    final iconColor = isDestructive ? AppColors.error : AppColors.primary;

    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isDestructive
              ? const Color(0xFFFEE2E2)
              : AppColors.surfaceMuted,
          borderRadius: AppRadius.borderMd,
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(
        title,
        style: AppTypography.bodyLarge.copyWith(
          color: titleColor,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
      ),
      trailing: Icon(
        Icons.chevron_right_rounded,
        color: isDestructive ? AppColors.error : AppColors.textSecondary,
      ),
      onTap: onTap,
    );
  }
}

class _HospitalAccountView extends StatelessWidget {
  final HospitalState state;
  final VoidCallback onSignOut;

  const _HospitalAccountView({
    required this.state,
    required this.onSignOut,
  });

  @override
  Widget build(BuildContext context) {
    final hospital = state.profile!;
    final locationText = [hospital.city, hospital.state]
        .whereType<String>()
        .where((s) => s.isNotEmpty)
        .join(', ');

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Hospital Dashboard'),
        actions: [
          IconButton(
            tooltip: 'Browse Doctors',
            icon: const Icon(Icons.search_rounded),
            onPressed: () => context.go(AppRouter.doctorNetworkRoute),
          ),
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(AppRouter.settingsRoute),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          context.read<HospitalBloc>().add(
            const HospitalProfileRefreshRequested(),
          );
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.sm,
            horizontal: AppSpacing.md,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. HOSPITAL HERO CARD
              AppCard(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: AppColors.primary.withAlpha(25),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.primary,
                              width: 1.5,
                            ),
                          ),
                          child: const Icon(
                            Icons.local_hospital_rounded,
                            color: AppColors.primary,
                            size: 32,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                hospital.name,
                                style: AppTypography.titleLarge.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                hospital.type,
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (locationText.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Text(
                                  locationText,
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const Divider(height: 1),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      children: [
                        if (hospital.isVerified)
                          const StatusChip(
                            label: 'Verified Institution',
                            tone: AppStatusTone.success,
                          ),
                        if (hospital.bedCount != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceMuted,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '🛏️ ${hospital.bedCount} Beds Capacity',
                              style: AppTypography.caption.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // 2. QUICK ACTIONS
              Row(
                children: [
                  Expanded(
                    child: _HospitalActionCard(
                      icon: Icons.add_circle_outline_rounded,
                      title: 'Post Shift',
                      subtitle: 'Require Doctor',
                      color: AppColors.primary,
                      onTap: () {
                        showDialog<void>(
                          context: context,
                          builder: (ctx) =>
                              const CreateShiftRequirementDialog(),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: _HospitalActionCard(
                      icon: Icons.people_outline_rounded,
                      title: 'Candidates',
                      subtitle: '${state.candidates.length} Available',
                      color: const Color(0xFF059669),
                      onTap: () => context.go(AppRouter.doctorNetworkRoute),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: _HospitalActionCard(
                      icon: Icons.work_outline_rounded,
                      title: 'Post Job',
                      subtitle: 'Recruit Doctors',
                      color: const Color(0xFF7C3AED),
                      onTap: () => context.go(AppRouter.jobsRoute),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: _HospitalActionCard(
                      icon: Icons.calendar_today_outlined,
                      title: 'My Shifts',
                      subtitle: '${state.myShifts.length} Active',
                      color: const Color(0xFFEA580C),
                      onTap: () => context.push('${AppRouter.availabilityRoute}?tab=1'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              // 3. POSTED SHIFT REQUIREMENTS
              Text(
                'Active Shift Requirements (${state.myShifts.length})',
                style: AppTypography.titleMedium.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              if (state.myShifts.isEmpty)
                AppCard(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Center(
                    child: Text(
                      'No open shift requirements. Tap "Post Shift" to recruit doctors.',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                )
              else
                for (final shift in state.myShifts)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: AppCard(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                shift.requirementDate,
                                style: AppTypography.titleSmall.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${shift.startTime} - ${shift.endTime}',
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: shift.urgency.toUpperCase() == 'IMMEDIATE'
                                      ? const Color(0xFFFEE2E2)
                                      : const Color(0xFFFEF3C7),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  shift.urgency,
                                  style: AppTypography.caption.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: shift.urgency.toUpperCase() == 'IMMEDIATE'
                                        ? const Color(0xFFDC2626)
                                        : const Color(0xFFD97706),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Text(
                                '₹${shift.compensation} / shift',
                                style: AppTypography.bodyMedium.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                '• ${shift.doctorsRequired} doctor(s) required',
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          if (shift.notes != null && shift.notes!.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              shift.notes!,
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
              const SizedBox(height: AppSpacing.lg),

              // 4. AVAILABLE CANDIDATES
              Text(
                'Recommended Doctor Candidates (${state.candidates.length})',
                style: AppTypography.titleMedium.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              for (final doctor in state.candidates)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: AppCard(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Row(
                      children: [
                        DoctorAvatar(
                          firstName: doctor.fullName,
                          size: 40,
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Dr. ${doctor.fullName}',
                                style: AppTypography.bodyLarge.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (doctor.headline != null)
                                Text(
                                  doctor.headline!,
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              if (doctor.experienceYears != null)
                                Text(
                                  '${doctor.experienceYears!.toInt()} years experience',
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        OutlinedButton(
                          onPressed: () =>
                              context.go(AppRouter.doctorNetworkRoute),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            minimumSize: const Size(60, 32),
                          ),
                          child: const Text('View'),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: AppSpacing.lg),

              // 5. SIGN OUT BUTTON
              AppCard(
                padding: EdgeInsets.zero,
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(AppSpacing.xs),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEE2E2),
                      borderRadius: AppRadius.borderMd,
                    ),
                    child: const Icon(
                      Icons.logout_rounded,
                      color: AppColors.error,
                      size: 20,
                    ),
                  ),
                  title: Text(
                    'Sign Out',
                    style: AppTypography.bodyLarge.copyWith(
                      color: AppColors.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: onSignOut,
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
            ],
          ),
        ),
      ),
    );
  }
}

class _HospitalActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _HospitalActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.borderMd,
      child: AppCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.xs),
              decoration: BoxDecoration(
                color: color.withAlpha(25),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              title,
              style: AppTypography.bodyMedium.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              subtitle,
              style: AppTypography.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
