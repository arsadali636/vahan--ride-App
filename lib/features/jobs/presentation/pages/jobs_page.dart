import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/app_router.dart';
import '../../../../app/dependency_injection.dart';
import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/components/app_empty_view.dart';
import '../../../../design_system/components/app_error_view.dart';
import '../../../../design_system/components/app_loader.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import '../../domain/repositories/jobs_repository.dart';
import '../bloc/jobs_bloc.dart';
import '../bloc/jobs_event.dart';
import '../bloc/jobs_state.dart';
import '../widgets/job_card.dart';
import '../widgets/job_filter_sheet.dart';
import 'job_detail_page.dart';

class JobsPage extends StatefulWidget {
  final JobsBloc? bloc;

  const JobsPage({super.key, this.bloc});

  @override
  State<JobsPage> createState() => _JobsPageState();
}

class _JobsPageState extends State<JobsPage> {
  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, String>> _categories = [
    {'label': 'All Jobs', 'value': 'ALL'},
    {'label': 'Locum / Visiting', 'value': 'LOCUM_VISITING'},
    {'label': 'Full Time', 'value': 'FULL_TIME'},
    {'label': 'Part Time', 'value': 'PART_TIME'},
    {'label': '🔴 Urgent', 'value': 'URGENT'},
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openFilterSheet(BuildContext context, JobsState state) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => JobFilterSheet(
        initialJobType: state.filterJobType,
        initialCity: state.filterCity,
        initialIsUrgent: state.filterIsUrgent,
        onApply: (jobType, city, isUrgent) {
          context.read<JobsBloc>().add(
            JobsFilterApplied(jobType: jobType, city: city, isUrgent: isUrgent),
          );
        },
        onClear: () {
          context.read<JobsBloc>().add(const JobsFilterCleared());
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.bloc != null) {
      return BlocProvider<JobsBloc>.value(
        value: widget.bloc!,
        child: _buildScaffold(context),
      );
    }

    if (!DependencyInjection.isRegistered<JobsRepository>()) {
      return const Scaffold(body: Center(child: Text('Opportunities')));
    }

    return BlocProvider<JobsBloc>(
      create: (_) =>
          JobsBloc(repository: DependencyInjection.get<JobsRepository>())
            ..add(const JobsLoadRequested()),
      child: _buildScaffold(context),
    );
  }

  Widget _buildScaffold(BuildContext context) {
    return Builder(
      builder: (context) {
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: Text(
              'Opportunities',
              style: AppTypography.titleLarge.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            backgroundColor: Colors.white,
            elevation: 0,
            actions: [
              TextButton.icon(
                onPressed: () => context.push(AppRouter.applicationsRoute),
                icon: const Icon(
                  Icons.assignment_outlined,
                  size: 18,
                  color: AppColors.primary,
                ),
                label: Text(
                  'My Applications',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
            ],
          ),
          body: BlocListener<JobsBloc, JobsState>(
            listener: (context, state) {
              if (state.actionMessage != null) {
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: Text(state.actionMessage!),
                      behavior: SnackBarBehavior.floating,
                      duration: const Duration(seconds: 2),
                    ),
                  );
              }
            },
            child: Column(
              children: [
                _buildSearchAndFilters(context),
                _buildCategoryTabs(context),
                _buildResultsSubheader(context),
                Expanded(child: _buildJobList(context)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSearchAndFilters(BuildContext context) {
    final bloc = context.read<JobsBloc>();
    final filterCount = context.select<JobsBloc, int>(
      (b) => b.state.activeFiltersCount,
    );

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.xs,
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchController,
              onChanged: (val) => bloc.add(JobsSearchChanged(val)),
              decoration: InputDecoration(
                hintText: 'Search jobs by title, hospital…',
                hintStyle: AppTypography.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  size: 20,
                  color: AppColors.textSecondary,
                ),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          bloc.add(const JobsSearchChanged(''));
                        },
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                filled: true,
                fillColor: const Color(0xFFF4F6F9),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          OutlinedButton(
            onPressed: () => _openFilterSheet(context, bloc.state),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              side: BorderSide(
                color: filterCount > 0 ? AppColors.primary : AppColors.border,
              ),
              backgroundColor: filterCount > 0
                  ? AppColors.primary.withValues(alpha: 0.08)
                  : Colors.white,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.tune_rounded,
                  size: 18,
                  color: filterCount > 0
                      ? AppColors.primary
                      : AppColors.textSecondary,
                ),
                if (filterCount > 0) ...[
                  const SizedBox(width: 4),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$filterCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryTabs(BuildContext context) {
    final activeCategory = context.select<JobsBloc, String>(
      (b) => b.state.activeCategory,
    );

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        child: Row(
          children: _categories.map((cat) {
            final isSelected = cat['value'] == activeCategory;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(cat['label']!),
                selected: isSelected,
                onSelected: (selected) {
                  if (selected) {
                    context.read<JobsBloc>().add(
                      JobsCategoryChanged(cat['value']!),
                    );
                  }
                },
                selectedColor: const Color(0xFFE8F1FF),
                backgroundColor: const Color(0xFFF5F6F8),
                labelStyle: TextStyle(
                  color: isSelected ? AppColors.primary : AppColors.textPrimary,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  fontSize: 13,
                ),
                side: BorderSide(
                  color: isSelected ? AppColors.primary : AppColors.border,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildResultsSubheader(BuildContext context) {
    return BlocBuilder<JobsBloc, JobsState>(
      builder: (context, state) {
        if (state.status == JobsStatus.loaded) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: 8,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${state.jobs.length} Jobs Found',
                  style: AppTypography.caption.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  'Sort: Most Recent',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildJobList(BuildContext context) {
    return BlocBuilder<JobsBloc, JobsState>(
      builder: (context, state) {
        if (state.isLoading) {
          return const Center(
            child: AppLoader(label: 'Finding job opportunities…'),
          );
        }

        if (state.status == JobsStatus.failure) {
          return AppErrorView(
            title: 'Could not load jobs',
            message: state.error?.message,
            onRetry: () =>
                context.read<JobsBloc>().add(const JobsLoadRequested()),
          );
        }

        if (state.jobs.isEmpty) {
          return const AppEmptyView(
            title: 'No jobs match your criteria',
            message: 'Try adjusting your search terms or clearing filters.',
            icon: Icons.work_off_outlined,
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            context.read<JobsBloc>().add(
              const JobsLoadRequested(refresh: true),
            );
          },
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 4),
            itemCount: state.jobs.length,
            itemBuilder: (context, index) {
              final job = state.jobs[index];
              final isSaved = state.savedJobIds.contains(job.id);
              final isApplied = state.appliedJobIds.contains(job.id);

              return JobCard(
                key: ValueKey('job-${job.id}'),
                job: job,
                isSaved: isSaved,
                isApplied: isApplied,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => JobDetailPage(
                        jobId: job.id,
                        initialIsSaved: isSaved,
                        initialIsApplied: isApplied,
                      ),
                    ),
                  );
                },
                onApply: () {
                  context.read<JobsBloc>().add(JobApplyRequested(job.id));
                },
                onSave: () {
                  context.read<JobsBloc>().add(JobSaveToggled(job.id));
                },
              );
            },
          ),
        );
      },
    );
  }
}
