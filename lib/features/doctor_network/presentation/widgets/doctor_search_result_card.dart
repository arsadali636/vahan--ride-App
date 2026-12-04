import 'package:flutter/material.dart';

import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/components/app_card.dart';
import '../../../../design_system/components/doctor_avatar.dart';
import '../../../../design_system/components/status_chip.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import '../../../professional_identity/presentation/utils/specialty_resolver.dart';
import '../../domain/entities/doctor_search_result.dart';

/// Doctor entry card in the network discovery directory matching Web Application.
class DoctorSearchResultCard extends StatelessWidget {
  final DoctorSearchResult result;
  final VoidCallback onTap;
  final VoidCallback? onConnect;
  final String connectionStatus; // 'NONE', 'PENDING', 'ACCEPTED'

  const DoctorSearchResultCard({
    super.key,
    required this.result,
    required this.onTap,
    this.onConnect,
    this.connectionStatus = 'NONE',
  });

  @override
  Widget build(BuildContext context) {
    final specialtyName = resolveSpecialty(result.primarySpecializationId);
    final locationLabel = result.locationLabel;
    final subtitleParts = <String>[
      if (specialtyName.isNotEmpty)
        specialtyName
      else if (result.primarySpecializationId != null &&
          result.primarySpecializationId!.isNotEmpty)
        result.primarySpecializationId!,
      if (locationLabel != null && locationLabel.isNotEmpty) locationLabel,
    ];

    return AppCard(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 6,
      ),
      padding: const EdgeInsets.all(AppSpacing.md),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DoctorAvatar(
                firstName: result.firstName,
                lastName: result.lastName,
                size: 48,
                verified: result.isVerified,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            result.displayName,
                            style: AppTypography.titleSmall.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (result.isVerified) ...[
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.verified_rounded,
                            size: 16,
                            color: AppColors.primary,
                          ),
                        ],
                      ],
                    ),
                    if (result.headline != null &&
                        result.headline!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        result.headline!,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    if (subtitleParts.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitleParts.join(' • '),
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ] else if (result.headline == null ||
                        result.headline!.isEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        'Doctor',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        if (result.experienceYears > 0) ...[
                          Icon(
                            Icons.work_outline_rounded,
                            size: 13,
                            color: AppColors.textSecondary.withValues(
                              alpha: 0.8,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Builder(
                            builder: (context) {
                              final exp = result.experienceYears;
                              final label = exp == exp.roundToDouble()
                                  ? '${exp.toInt()}'
                                  : '$exp';
                              return Text(
                                '$label yrs experience',
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              );
                            },
                          ),
                          const SizedBox(width: AppSpacing.sm),
                        ],
                        if (locationLabel != null &&
                            locationLabel.isNotEmpty) ...[
                          Icon(
                            Icons.location_on_outlined,
                            size: 13,
                            color: AppColors.textSecondary.withValues(
                              alpha: 0.8,
                            ),
                          ),
                          const SizedBox(width: 2),
                          Flexible(
                            child: Text(
                              locationLabel,
                              style: AppTypography.caption.copyWith(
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
                ),
              ),
            ],
          ),
          if (result.openToOpportunities) ...[
            const SizedBox(height: AppSpacing.xs),
            const StatusChip(
              label: 'Open to opportunities',
              tone: AppStatusTone.success,
              icon: Icons.waving_hand_outlined,
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          const Divider(height: 1, thickness: 0.8, color: AppColors.border),
          const SizedBox(height: AppSpacing.xs),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OutlinedButton(
                onPressed: onTap,
                style: OutlinedButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  side: const BorderSide(color: AppColors.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: Text(
                  'View Profile',
                  style: AppTypography.caption.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              _buildConnectButton(context),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildConnectButton(BuildContext context) {
    final status = connectionStatus.toUpperCase();
    if (status == 'ACCEPTED') {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: AppColors.success.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_rounded, size: 14, color: AppColors.success),
            const SizedBox(width: 4),
            Text(
              'Connected',
              style: AppTypography.caption.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.success,
              ),
            ),
          ],
        ),
      );
    }

    if (status == 'PENDING') {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: AppColors.warning.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.warning.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.schedule_rounded,
              size: 14,
              color: AppColors.warning,
            ),
            const SizedBox(width: 4),
            Text(
              'Pending',
              style: AppTypography.caption.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.warning,
              ),
            ),
          ],
        ),
      );
    }

    return ElevatedButton.icon(
      onPressed: onConnect,
      icon: const Icon(
        Icons.person_add_outlined,
        size: 14,
        color: Colors.white,
      ),
      label: Text(
        'Connect',
        style: AppTypography.caption.copyWith(
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        visualDensity: VisualDensity.compact,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }
}
