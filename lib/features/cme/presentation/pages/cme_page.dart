import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/dependency_injection.dart';
import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/components/app_empty_view.dart';
import '../../../../design_system/components/app_error_view.dart';
import '../../../../design_system/components/app_loader.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import '../../domain/entities/cme_credit.dart';
import '../../domain/entities/cme_summary.dart';
import '../bloc/cme_bloc.dart';
import '../bloc/cme_event.dart';
import '../bloc/cme_state.dart';
import '../dialogs/log_cme_dialog.dart';

class CmePage extends StatelessWidget {
  final CmeBloc? bloc;

  const CmePage({super.key, this.bloc});

  @override
  Widget build(BuildContext context) {
    if (bloc != null) {
      return BlocProvider<CmeBloc>.value(value: bloc!, child: const _CmeBody());
    }
    return BlocProvider<CmeBloc>(
      create: (_) => DependencyInjection.get<CmeBloc>(),
      child: const _CmeBody(),
    );
  }
}

class _CmeBody extends StatefulWidget {
  const _CmeBody();

  @override
  State<_CmeBody> createState() => _CmeBodyState();
}

class _CmeBodyState extends State<_CmeBody> {
  @override
  void initState() {
    super.initState();
    context.read<CmeBloc>().add(const CmeLoadRequested());
  }

  void _confirmDelete(BuildContext context, CmeCredit credit) {
    showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete CME Record?'),
        content: Text(
          'Are you sure you want to delete "${credit.title}"? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              context.read<CmeBloc>().add(CmeDeleteRequested(credit.id));
            },
            child: const Text(
              'Delete',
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
      appBar: AppBar(
        title: const Text('CME & Certifications'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            tooltip: 'Log CME',
            onPressed: () => LogCmeDialog.show(context),
          ),
        ],
      ),
      body: BlocConsumer<CmeBloc, CmeState>(
        listener: (context, state) {
          if (state.status == CmeStatus.success && state.message != null) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(state.message!)));
          } else if (state.status == CmeStatus.failure &&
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
            return const AppLoader(label: 'Loading CME credits…');
          }

          if (state.status == CmeStatus.failure && state.credits.isEmpty) {
            return AppErrorView(
              title: 'Could not load CME records',
              message: state.failure?.message,
              onRetry: () =>
                  context.read<CmeBloc>().add(const CmeLoadRequested()),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              context.read<CmeBloc>().add(const CmeLoadRequested());
            },
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                _CmeSummaryCard(summary: state.summary),
                const SizedBox(height: AppSpacing.md),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Credits History (${state.credits.length})',
                      style: AppTypography.titleMedium.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => LogCmeDialog.show(context),
                      icon: const Icon(
                        Icons.add_circle_outline_rounded,
                        size: 18,
                      ),
                      label: const Text('Log Credit'),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                if (state.credits.isEmpty)
                  AppEmptyView(
                    title: 'No CME credits logged yet',
                    message:
                        'Keep your medical license current by recording conferences, workshops and accreditations.',
                    icon: Icons.workspace_premium_outlined,
                  )
                else
                  ...state.credits.map(
                    (credit) => _CmeCreditCard(
                      credit: credit,
                      onDelete: () => _confirmDelete(context, credit),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _CmeSummaryCard extends StatelessWidget {
  final CmeSummary? summary;

  const _CmeSummaryCard({this.summary});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.workspace_premium_rounded,
                color: AppColors.primary,
                size: 22,
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                'CME Overview',
                style: AppTypography.titleMedium.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: _SummaryMetric(
                  label: 'Total Earned',
                  value: (summary?.totalCredits ?? 0.0).toStringAsFixed(1),
                  color: AppColors.primary,
                ),
              ),
              Container(width: 1, height: 40, color: AppColors.divider),
              Expanded(
                child: _SummaryMetric(
                  label: 'Verified',
                  value: (summary?.verifiedCredits ?? 0.0).toStringAsFixed(1),
                  color: AppColors.success,
                ),
              ),
              Container(width: 1, height: 40, color: AppColors.divider),
              Expanded(
                child: _SummaryMetric(
                  label: 'Pending',
                  value: (summary?.pendingCredits ?? 0.0).toStringAsFixed(1),
                  color: AppColors.warning,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _SummaryMetric({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: AppTypography.headingMedium.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _CmeCreditCard extends StatelessWidget {
  final CmeCredit credit;
  final VoidCallback onDelete;

  const _CmeCreditCard({required this.credit, required this.onDelete});

  Color _statusColor(String status) {
    switch (status.toUpperCase()) {
      case 'VERIFIED':
        return AppColors.success;
      case 'PENDING':
        return AppColors.warning;
      case 'REJECTED':
        return AppColors.error;
      default:
        return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(credit.status);

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  credit.title,
                  style: AppTypography.bodyLarge.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  credit.status.toUpperCase(),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          if (credit.provider != null && credit.provider!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              credit.provider!,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Icon(Icons.stars_rounded, size: 16, color: AppColors.primary),
              const SizedBox(width: 4),
              Text(
                '${credit.credits} Credits',
                style: AppTypography.bodySmall.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Icon(
                Icons.event_available_rounded,
                size: 16,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 4),
              Text(
                credit.completionDate,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const Spacer(),
              if (credit.certificateFileId != null) ...[
                Tooltip(
                  message: 'Certificate attached',
                  child: Icon(
                    Icons.assignment_turned_in_rounded,
                    size: 18,
                    color: AppColors.success,
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
              ],
              IconButton(
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  size: 18,
                  color: AppColors.error,
                ),
                tooltip: 'Delete entry',
                onPressed: onDelete,
                constraints: const BoxConstraints(),
                padding: const EdgeInsets.all(4),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
