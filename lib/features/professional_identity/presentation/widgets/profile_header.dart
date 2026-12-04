import 'package:flutter/material.dart';

import '../../../../design_system/components/doctor_avatar.dart';
import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/radius/app_radius.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import '../../domain/entities/doctor_profile.dart';
import 'verification_status_chip.dart';

/// Clean display header for a doctor profile: avatar, display name, verification
/// chip and headline on a crisp white surface with subtle border (no gradients).
class ProfileHeader extends StatelessWidget {
  final DoctorProfile profile;

  const ProfileHeader({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surface,
        borderRadius: AppRadius.borderXl,
        border: Border.all(
          color: isDark ? AppColors.borderStrong : AppColors.border,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DoctorAvatar(
            firstName: profile.firstName,
            lastName: profile.lastName,
            photoUrl: profile.photoFileId,
            size: 80,
            verified: profile.isVerified,
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        profile.displayName,
                        style: AppTypography.headingMedium,
                      ),
                    ),
                    if (profile.isVerified)
                      const Icon(
                        Icons.verified,
                        color: AppColors.primary,
                        size: 20,
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                VerificationStatusChip(status: profile.verificationStatus),
                if (profile.headline != null &&
                    profile.headline!.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    profile.headline!,
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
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
}
