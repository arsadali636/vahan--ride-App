import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/dependency_injection.dart';
import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/components/app_empty_view.dart';
import '../../../../design_system/components/app_error_view.dart';
import '../../../../design_system/components/app_loader.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import '../../domain/entities/job_application.dart';
import '../bloc/applications_bloc.dart';
import '../bloc/applications_event.dart';
import '../bloc/applications_state.dart';

class ApplicationsPage extends StatelessWidget {
  final ApplicationsBloc? bloc;

  const ApplicationsPage({super.key, this.bloc});

  @override
  Widget build(BuildContext context) {
    if (bloc != null) {
      return BlocProvider<ApplicationsBloc>.value(
        value: bloc!,
        child: const _ApplicationsBody(),
      );
    }
    return BlocProvider<ApplicationsBloc>(
      create: (_) => DependencyInjection.get<ApplicationsBloc>(),
      child: const _ApplicationsBody(),
    );
  }
}

class _ApplicationsBody extends StatefulWidget {
  const _ApplicationsBody();

  @override
  State<_ApplicationsBody> createState() => _ApplicationsBodyState();
}

class _ApplicationsBodyState extends State<_ApplicationsBody> {
  @override
  void initState() {
    super.initState();
    context.read<ApplicationsBloc>().add(const ApplicationsLoadRequested());
  }

  void _showApplicationDetails(JobApplication app) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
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
              app.jobTitle,
              style: AppTypography.titleLarge.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              app.hospitalName,
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            const Divider(),
            const SizedBox(height: AppSpacing.sm),
            _detailRow('Current Status', app.status.replaceAll('_', ' ')),
            _detailRow('Applied On', app.appliedAt),
            _detailRow('Application ID', app.applicationId),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: AppTypography.bodyMedium.copyWith(
              fontWeight: FontWeight.w600,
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
      appBar: AppBar(title: const Text('My Job Applications')),
      body: BlocConsumer<ApplicationsBloc, ApplicationsState>(
        listener: (context, state) {
          if (state.status == ApplicationsStatus.failure &&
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
            return const AppLoader(label: 'Loading job applications…');
          }

          if (state.status == ApplicationsStatus.failure &&
              state.applications.isEmpty) {
            return AppErrorView(
              title: 'Could not load applications',
              message: state.failure?.message,
              onRetry: () => context.read<ApplicationsBloc>().add(
                const ApplicationsLoadRequested(),
              ),
            );
          }

          return Column(
            children: [
              _FilterBar(state: state),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    context.read<ApplicationsBloc>().add(
                      const ApplicationsLoadRequested(),
                    );
                  },
                  child: state.filteredApplications.isEmpty
                      ? ListView(
                          children: [
                            const SizedBox(height: 60),
                            AppEmptyView(
                              title:
                                  'Track all your job applications in one place',
                              message:
                                  'When you apply for vacancies across verified hospitals, your status updates will appear here.',
                              icon: Icons.assignment_outlined,
                            ),
                          ],
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          itemCount: state.filteredApplications.length,
                          itemBuilder: (context, index) {
                            final app = state.filteredApplications[index];
                            return _ApplicationCard(
                              application: app,
                              onTap: () => _showApplicationDetails(app),
                            );
                          },
                        ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  final ApplicationsState state;

  const _FilterBar({required this.state});

  @override
  Widget build(BuildContext context) {
    final filters = [
      {'key': 'ALL', 'label': 'All'},
      {'key': 'ACTIVE', 'label': 'Active (${state.activeCount})'},
      {'key': 'INTERVIEW', 'label': 'Interview'},
      {'key': 'OFFERS', 'label': 'Offers (${state.offerCount})'},
      {'key': 'CLOSED', 'label': 'Closed'},
    ];

    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: filters.map((f) {
            final key = f['key']!;
            final label = f['label']!;
            final isSelected = state.currentFilter == key;

            return Padding(
              padding: const EdgeInsets.only(right: AppSpacing.xs),
              child: ChoiceChip(
                label: Text(label),
                selected: isSelected,
                selectedColor: AppColors.primary,
                backgroundColor: AppColors.background,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : AppColors.textPrimary,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  fontSize: 12,
                ),
                onSelected: (_) {
                  context.read<ApplicationsBloc>().add(
                    ApplicationsFilterChanged(key),
                  );
                },
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _ApplicationCard extends StatelessWidget {
  final JobApplication application;
  final VoidCallback onTap;

  const _ApplicationCard({required this.application, required this.onTap});

  Color _statusColor(String status) {
    switch (status.toUpperCase()) {
      case 'INTERVIEW':
        return Colors.purple;
      case 'SHORTLISTED':
        return AppColors.success;
      case 'OFFER':
        return AppColors.warning;
      case 'APPLIED':
        return AppColors.primary;
      case 'REJECTED':
        return AppColors.error;
      case 'WITHDRAWN':
      default:
        return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(application.status);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: const Icon(
                Icons.local_hospital_rounded,
                color: AppColors.primary,
                size: 24,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    application.jobTitle,
                    style: AppTypography.titleMedium.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    application.hospitalName,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          application.status.replaceAll('_', ' ').toUpperCase(),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: statusColor,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        'Applied ${application.appliedAt}',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textSecondary,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
