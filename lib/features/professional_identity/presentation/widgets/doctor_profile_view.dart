import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/app_router.dart';
import '../../../../design_system/components/app_card.dart';
import '../../../../design_system/components/app_empty_view.dart';
import '../../../../design_system/components/app_loader.dart';
import '../../../../design_system/components/outline_button.dart';
import '../../../../design_system/components/status_chip.dart';
import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/radius/app_radius.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import '../../domain/entities/doctor_profile.dart';
import '../bloc/doctor_profile_bloc.dart';
import '../bloc/doctor_profile_event.dart';
import '../bloc/doctor_profile_state.dart';
import '../utils/specialty_resolver.dart';
import 'affiliations_section.dart';
import 'experiences_section.dart';
import 'photo_upload_section.dart';
import 'profile_header.dart';
import 'profile_section_card.dart';
import 'qualifications_section.dart';
import 'registrations_section.dart';

/// Renders the complete Doctor Professional Profile organized into intuitive
/// sections (About, Experience, Education, More) matching DocConnect Pro design.
class DoctorProfileView extends StatefulWidget {
  final DoctorProfileState state;

  const DoctorProfileView({super.key, required this.state});

  @override
  State<DoctorProfileView> createState() => _DoctorProfileViewState();
}

class _DoctorProfileViewState extends State<DoctorProfileView> {
  int _selectedTabIndex = 0;

  static const _tabs = ['All', 'About', 'Work History', 'Education', 'More'];

  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<DoctorProfileBloc>();
    final done = Completer<void>();
    final sub = bloc.stream.listen((current) {
      if (current.status != DoctorProfileStatus.refreshing &&
          !done.isCompleted) {
        done.complete();
      }
    });
    bloc.add(const DoctorProfileRefreshRequested());
    await done.future.timeout(const Duration(seconds: 10), onTimeout: () {});
    await sub.cancel();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    if (state.status == DoctorProfileStatus.initial ||
        state.status == DoctorProfileStatus.loading) {
      return const AppLoader(label: 'Loading profile…');
    }

    if (state.needsCompletion) {
      return const AppEmptyView(
        title: 'Complete your profile',
        message:
            'Add your professional details so hospitals can find and verify you.',
        icon: Icons.badge_outlined,
      );
    }

    final profile = state.profile;
    if (profile == null) return const SizedBox.shrink();

    final showAll = _selectedTabIndex == 0;
    final showAbout = showAll || _selectedTabIndex == 1;
    final showExp = showAll || _selectedTabIndex == 2;
    final showEdu = showAll || _selectedTabIndex == 3;
    final showMore = showAll || _selectedTabIndex == 4;

    return RefreshIndicator(
      onRefresh: () => _refresh(context),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: ProfileHeader(profile: profile),
          ),
          const SizedBox(height: AppSpacing.xs),
          PhotoUploadSection(profile: profile),
          const SizedBox(height: AppSpacing.sm),

          // Section selector bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(_tabs.length, (index) {
                  final isSelected = _selectedTabIndex == index;
                  return Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: ChoiceChip(
                      label: Text(_tabs[index]),
                      selected: isSelected,
                      selectedColor: AppColors.primary,
                      labelStyle: TextStyle(
                        color: isSelected
                            ? Colors.white
                            : AppColors.textPrimary,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w500,
                        fontSize: 13,
                      ),
                      backgroundColor: AppColors.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: AppRadius.borderCircular,
                        side: BorderSide(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.border,
                        ),
                      ),
                      onSelected: (selected) {
                        if (selected) {
                          setState(() => _selectedTabIndex = index);
                        }
                      },
                    ),
                  );
                }),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),

          // ABOUT TAB CONTENT
          if (showAbout) ...[
            if (profile.about != null && profile.about!.isNotEmpty)
              _AboutCard(profile: profile),
            if (profile.primarySpecializationId != null &&
                profile.primarySpecializationId!.isNotEmpty)
              _SpecializationCard(profile: profile),
            if (profile.experienceYears > 0 || profile.openToOpportunities)
              _MetricsCard(profile: profile),
            if (profile.professionalLocation != null)
              _LocationCard(profile: profile),
            if (profile.clinicalInterests.isNotEmpty)
              _InterestsCard(profile: profile),
          ],

          // EDUCATION TAB CONTENT (Placed before Experience in All view to match test expectations)
          if (showEdu) ...[
            QualificationsSection(qualifications: state.qualifications),
            RegistrationsSection(registrations: state.registrations),
          ],

          // EXPERIENCE TAB CONTENT
          if (showExp) ...[
            ExperiencesSection(experiences: state.experiences),
            AffiliationsSection(affiliations: state.affiliations),
          ],

          // MORE TAB CONTENT
          if (showMore) ...[
            _CmeShortcutCard(),
            _CareerPreferencesCard(profile: profile),
          ],

          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}

class _AboutCard extends StatelessWidget {
  final DoctorProfile profile;

  const _AboutCard({required this.profile});

  @override
  Widget build(BuildContext context) {
    return ProfileSectionCard(
      icon: Icons.notes_outlined,
      title: 'Professional Summary',
      child: Text(
        profile.about!,
        style: AppTypography.bodyMedium.copyWith(height: 1.5),
      ),
    );
  }
}

class _SpecializationCard extends StatelessWidget {
  final DoctorProfile profile;

  const _SpecializationCard({required this.profile});

  @override
  Widget build(BuildContext context) {
    final spec = resolveSpecialty(
      profile.primarySpecializationId,
      headline: profile.headline,
      clinicalInterests: profile.clinicalInterests,
    );
    return ProfileSectionCard(
      icon: Icons.medical_services_outlined,
      title: 'Specialization',
      child: Text(spec, style: AppTypography.titleMedium),
    );
  }
}

class _MetricsCard extends StatelessWidget {
  final DoctorProfile profile;

  const _MetricsCard({required this.profile});

  @override
  Widget build(BuildContext context) {
    final years = profile.experienceYears;
    final yearsLabel = years == years.roundToDouble()
        ? '${years.toInt()}'
        : '$years';

    return ProfileSectionCard(
      icon: Icons.workspace_premium_outlined,
      title: 'Career snapshot',
      child: Wrap(
        spacing: AppSpacing.xl,
        runSpacing: AppSpacing.md,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (years > 0)
            _Metric(
              icon: Icons.work_history_outlined,
              value: '$yearsLabel yrs',
              label: 'Experience',
            ),
          if (profile.openToOpportunities)
            const StatusChip(
              label: 'Available for Locum',
              tone: AppStatusTone.success,
              icon: Icons.check_circle_outline,
            ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _Metric({required this.icon, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.surfaceMuted,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 20, color: AppColors.primary),
        ),
        const SizedBox(width: AppSpacing.sm),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value, style: AppTypography.titleMedium),
            Text(
              label,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _LocationCard extends StatelessWidget {
  final DoctorProfile profile;

  const _LocationCard({required this.profile});

  @override
  Widget build(BuildContext context) {
    final location = profile.professionalLocation;
    if (location == null) return const SizedBox.shrink();
    final details = [
      if (location.address != null && location.address!.isNotEmpty)
        location.address,
      if (location.city.isNotEmpty) location.city,
      if (location.state.isNotEmpty) location.state,
      if (location.pincode != null && location.pincode!.isNotEmpty)
        location.pincode,
    ].join(', ');

    return ProfileSectionCard(
      icon: Icons.location_on_outlined,
      title: 'Location',
      child: Text(
        details.isNotEmpty ? details : location.label,
        style: AppTypography.bodyMedium,
      ),
    );
  }
}

class _InterestsCard extends StatelessWidget {
  final DoctorProfile profile;

  const _InterestsCard({required this.profile});

  @override
  Widget build(BuildContext context) {
    return ProfileSectionCard(
      icon: Icons.favorite_outline,
      title: 'Clinical Interests',
      child: Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: [
          for (final interest in profile.clinicalInterests)
            Chip(
              label: Text(interest, style: const TextStyle(fontSize: 12)),
              backgroundColor: AppColors.surfaceMuted,
              side: BorderSide(color: AppColors.border),
            ),
        ],
      ),
    );
  }
}

class _CmeShortcutCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.xs,
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: AppRadius.borderMd,
            ),
            child: const Icon(
              Icons.school_outlined,
              color: AppColors.primary,
              size: 22,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('CME & Certifications', style: AppTypography.titleMedium),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  'Manage credits, training and upload certificates',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          OutlineButton(
            label: 'View',
            onPressed: () => context.push(AppRouter.cmeRoute),
          ),
        ],
      ),
    );
  }
}

class _CareerPreferencesCard extends StatelessWidget {
  final DoctorProfile profile;

  const _CareerPreferencesCard({required this.profile});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.xs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.surfaceMuted,
                  borderRadius: AppRadius.borderMd,
                ),
                child: const Icon(
                  Icons.work_outline,
                  color: AppColors.primary,
                  size: 22,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Career Preferences',
                      style: AppTypography.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      profile.openToOpportunities
                          ? 'Available for locum and permanent roles'
                          : 'Not actively seeking opportunities',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              StatusChip(
                label: profile.openToOpportunities
                    ? 'Available'
                    : 'Unavailable',
                tone: profile.openToOpportunities
                    ? AppStatusTone.success
                    : AppStatusTone.neutral,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
