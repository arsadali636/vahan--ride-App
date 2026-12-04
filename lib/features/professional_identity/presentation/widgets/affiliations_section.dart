import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../design_system/components/app_card.dart';
import '../../../../design_system/components/app_empty_view.dart';
import '../../../../design_system/components/app_section_header.dart';
import '../../../../design_system/components/outline_button.dart';
import '../../../../design_system/components/status_chip.dart';
import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/radius/app_radius.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import '../../domain/entities/doctor_affiliation.dart';
import '../bloc/doctor_profile_bloc.dart';
import '../bloc/doctor_profile_event.dart';
import '../dialogs/add_affiliation_dialog.dart';

/// Lists the profile's hospital affiliations with add and delete actions.
class AffiliationsSection extends StatelessWidget {
  final List<DoctorAffiliation> affiliations;

  const AffiliationsSection({super.key, required this.affiliations});

  Future<void> _onAdd(BuildContext context) async {
    final draft = await showAddAffiliationDialog(context);
    if (!context.mounted) return;
    if (draft == null) return;
    context.read<DoctorProfileBloc>().add(
      AddAffiliationRequested(
        hospitalName: draft.hospitalName,
        role: draft.role,
        startDate: draft.startDate,
        endDate: draft.endDate,
        isCurrent: draft.isCurrent,
      ),
    );
  }

  Future<void> _onDelete(BuildContext context, DoctorAffiliation item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove affiliation?'),
        content: Text(
          '${item.role} at ${item.hospitalName} will be removed from your affiliations.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (!context.mounted) return;
    if (confirmed == true && item.id != null) {
      context.read<DoctorProfileBloc>().add(
        DeleteAffiliationRequested(item.id!),
      );
    }
  }

  String _period(DoctorAffiliation item) {
    final start = item.startDate;
    final end = item.endDate;
    if (item.isCurrent) return '${start ?? '?'} — Present';
    if (start != null && end != null) return '$start — $end';
    return start ?? end ?? 'Duration not specified';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSectionHeader(
          title: 'Hospital Affiliations',
          action: OutlineButton(
            label: 'Add',
            icon: Icons.add,
            onPressed: () => _onAdd(context),
          ),
        ),
        if (affiliations.isEmpty)
          const AppEmptyView(
            title: 'No affiliations yet',
            message: 'Add hospitals and clinics where you consult or practice.',
            icon: Icons.local_hospital_outlined,
            fullScreen: false,
          )
        else
          for (final item in affiliations)
            AppCard(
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
                      Icons.local_hospital_outlined,
                      color: AppColors.primary,
                      size: 22,
                    ),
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
                                item.hospitalName,
                                style: AppTypography.titleMedium,
                              ),
                            ),
                            if (item.isCurrent)
                              const StatusChip(
                                label: 'Current',
                                tone: AppStatusTone.success,
                              )
                            else
                              const StatusChip(
                                label: 'Past',
                                tone: AppStatusTone.neutral,
                              ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          item.role,
                          style: AppTypography.bodyMedium.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          _period(item),
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (item.id != null)
                    IconButton(
                      tooltip: 'Remove',
                      icon: const Icon(Icons.delete_outline),
                      color: AppColors.error,
                      onPressed: () => _onDelete(context, item),
                    ),
                ],
              ),
            ),
      ],
    );
  }
}
