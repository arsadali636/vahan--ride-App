import 'package:flutter/material.dart';

import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import '../../../feed/domain/entities/feed_category.dart';

/// Horizontal category filter pill bar for DocConnect Pro Home Feed.
///
/// Maps categories to verified backend post types (CASE, ARTICLE, PHOTO, UPDATE).
/// Complies with the DocConnect Pro design system: #0066FF active pill, #FFFFFF
/// inactive card with #E4EAF2 border, and zero gradients.
class FeedCategoryBar extends StatelessWidget {
  final FeedCategory selectedCategory;
  final ValueChanged<FeedCategory> onCategorySelected;

  const FeedCategoryBar({
    super.key,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      color: AppColors.background,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs + 2,
        ),
        itemCount: FeedCategory.values.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.xs),
        itemBuilder: (context, index) {
          final category = FeedCategory.values[index];
          final isSelected = category == selectedCategory;

          return Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => onCategorySelected(category),
              borderRadius: BorderRadius.circular(20),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeInOut,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : AppColors.border,
                    width: 1.0,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  category.label,
                  style: AppTypography.labelMedium.copyWith(
                    color: isSelected ? Colors.white : AppColors.textSecondary,
                    fontWeight: isSelected
                        ? AppTypography.wBold
                        : AppTypography.wMedium,
                    fontSize: 12.5,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
