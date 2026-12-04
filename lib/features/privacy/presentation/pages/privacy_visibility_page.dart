// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/dependency_injection.dart';
import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/components/app_loader.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import '../bloc/privacy_bloc.dart';
import '../bloc/privacy_event.dart';
import '../bloc/privacy_state.dart';

class PrivacyVisibilityPage extends StatelessWidget {
  final PrivacyBloc? bloc;

  const PrivacyVisibilityPage({super.key, this.bloc});

  @override
  Widget build(BuildContext context) {
    if (bloc != null) {
      return BlocProvider<PrivacyBloc>.value(
        value: bloc!,
        child: const _PrivacyVisibilityBody(),
      );
    }
    return BlocProvider<PrivacyBloc>(
      create: (_) => DependencyInjection.get<PrivacyBloc>(),
      child: const _PrivacyVisibilityBody(),
    );
  }
}

class _PrivacyVisibilityBody extends StatefulWidget {
  const _PrivacyVisibilityBody();

  @override
  State<_PrivacyVisibilityBody> createState() => _PrivacyVisibilityBodyState();
}

class _PrivacyVisibilityBodyState extends State<_PrivacyVisibilityBody> {
  @override
  void initState() {
    super.initState();
    context.read<PrivacyBloc>().add(const PrivacyLoadRequested());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Privacy & Visibility')),
      body: BlocConsumer<PrivacyBloc, PrivacyState>(
        listener: (context, state) {
          if (state.status == PrivacyStatus.success && state.message != null) {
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
            return const AppLoader(label: 'Loading privacy settings…');
          }

          final profileVis = state.settings?.profileVisibility ?? 'EVERYONE';
          final careerVis =
              state.settings?.careerVisibility ?? 'VERIFIED_HOSPITALS_ONLY';

          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              _SectionContainer(
                title: 'Profile Visibility',
                subtitle:
                    'Control who can view your medical profile and credentials',
                children: [
                  RadioListTile<String>(
                    title: const Text('Everyone'),
                    subtitle: const Text(
                      'Anyone on DocConnect Pro can view your profile',
                    ),
                    value: 'EVERYONE',
                    groupValue: profileVis,
                    activeColor: AppColors.primary,
                    onChanged: (val) {
                      if (val != null) {
                        context.read<PrivacyBloc>().add(
                          PrivacyVisibilityUpdated(
                            profileVisibility: val,
                            careerVisibility: careerVis,
                          ),
                        );
                      }
                    },
                  ),
                  RadioListTile<String>(
                    title: const Text('Doctors Only'),
                    subtitle: const Text(
                      'Only verified doctors can view your profile',
                    ),
                    value: 'DOCTORS_ONLY',
                    groupValue: profileVis,
                    activeColor: AppColors.primary,
                    onChanged: (val) {
                      if (val != null) {
                        context.read<PrivacyBloc>().add(
                          PrivacyVisibilityUpdated(
                            profileVisibility: val,
                            careerVisibility: careerVis,
                          ),
                        );
                      }
                    },
                  ),
                  RadioListTile<String>(
                    title: const Text('Connections Only'),
                    subtitle: const Text(
                      'Only doctors you have connected with can view',
                    ),
                    value: 'CONNECTIONS_ONLY',
                    groupValue: profileVis,
                    activeColor: AppColors.primary,
                    onChanged: (val) {
                      if (val != null) {
                        context.read<PrivacyBloc>().add(
                          PrivacyVisibilityUpdated(
                            profileVisibility: val,
                            careerVisibility: careerVis,
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              _SectionContainer(
                title: 'Career Opportunity Visibility',
                subtitle:
                    'Determine which medical institutions can scout you for shifts and roles',
                children: [
                  RadioListTile<String>(
                    title: const Text('Verified Hospitals Only'),
                    subtitle: const Text(
                      'Hospitals verified by DocConnect Pro credential team',
                    ),
                    value: 'VERIFIED_HOSPITALS_ONLY',
                    groupValue: careerVis,
                    activeColor: AppColors.primary,
                    onChanged: (val) {
                      if (val != null) {
                        context.read<PrivacyBloc>().add(
                          PrivacyVisibilityUpdated(
                            profileVisibility: profileVis,
                            careerVisibility: val,
                          ),
                        );
                      }
                    },
                  ),
                  RadioListTile<String>(
                    title: const Text('Selected Hospitals'),
                    subtitle: const Text(
                      'Only chosen specific health networks',
                    ),
                    value: 'SELECTED_HOSPITALS',
                    groupValue: careerVis,
                    activeColor: AppColors.primary,
                    onChanged: (val) {
                      if (val != null) {
                        context.read<PrivacyBloc>().add(
                          PrivacyVisibilityUpdated(
                            profileVisibility: profileVis,
                            careerVisibility: val,
                          ),
                        );
                      }
                    },
                  ),
                  RadioListTile<String>(
                    title: const Text('Hidden'),
                    subtitle: const Text(
                      'Do not show my profile for new job or locum opportunities',
                    ),
                    value: 'HIDDEN',
                    groupValue: careerVis,
                    activeColor: AppColors.primary,
                    onChanged: (val) {
                      if (val != null) {
                        context.read<PrivacyBloc>().add(
                          PrivacyVisibilityUpdated(
                            profileVisibility: profileVis,
                            careerVisibility: val,
                          ),
                        );
                      }
                    },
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

class _SectionContainer extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<Widget> children;

  const _SectionContainer({
    required this.title,
    required this.subtitle,
    required this.children,
  });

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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.titleMedium.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const Divider(),
          ...children,
        ],
      ),
    );
  }
}
