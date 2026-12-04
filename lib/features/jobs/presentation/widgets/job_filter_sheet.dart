import 'package:flutter/material.dart';

import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';

class JobFilterSheet extends StatefulWidget {
  final String? initialJobType;
  final String? initialCity;
  final bool? initialIsUrgent;
  final void Function(String? jobType, String? city, bool? isUrgent) onApply;
  final VoidCallback onClear;

  const JobFilterSheet({
    super.key,
    this.initialJobType,
    this.initialCity,
    this.initialIsUrgent,
    required this.onApply,
    required this.onClear,
  });

  @override
  State<JobFilterSheet> createState() => _JobFilterSheetState();
}

class _JobFilterSheetState extends State<JobFilterSheet> {
  late String _selectedType;
  late final TextEditingController _cityController;
  late bool _urgentOnly;

  final List<Map<String, String>> _jobTypes = [
    {'label': 'All Types', 'value': 'ALL'},
    {'label': 'Full Time', 'value': 'FULL_TIME'},
    {'label': 'Part Time', 'value': 'PART_TIME'},
    {'label': 'Locum', 'value': 'LOCUM'},
    {'label': 'Visiting', 'value': 'VISITING'},
    {'label': 'Contract', 'value': 'CONTRACT'},
  ];

  @override
  void initState() {
    super.initState();
    _selectedType = widget.initialJobType ?? 'ALL';
    _cityController = TextEditingController(text: widget.initialCity ?? '');
    _urgentOnly = widget.initialIsUrgent ?? false;
  }

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(
        top: AppSpacing.lg,
        left: AppSpacing.lg,
        right: AppSpacing.lg,
        bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.lg,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Filter Jobs',
                  style: AppTypography.titleMedium.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Job Type',
              style: AppTypography.labelLarge.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            for (final type in _jobTypes)
              // ignore: deprecated_member_use
              RadioListTile<String>(
                title: Text(type['label']!, style: AppTypography.bodyMedium),
                value: type['value']!,
                // ignore: deprecated_member_use
                groupValue: _selectedType,
                dense: true,
                contentPadding: EdgeInsets.zero,
                activeColor: AppColors.primary,
                // ignore: deprecated_member_use
                onChanged: (val) {
                  if (val != null) setState(() => _selectedType = val);
                },
              ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'City',
              style: AppTypography.labelLarge.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            TextField(
              controller: _cityController,
              decoration: InputDecoration(
                hintText: 'e.g. Delhi, Mumbai',
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            CheckboxListTile(
              title: Text('Urgent only', style: AppTypography.bodyMedium),
              value: _urgentOnly,
              dense: true,
              contentPadding: EdgeInsets.zero,
              activeColor: AppColors.primary,
              controlAffinity: ListTileControlAffinity.leading,
              onChanged: (val) {
                setState(() => _urgentOnly = val ?? false);
              },
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      widget.onClear();
                      Navigator.of(context).pop();
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: const BorderSide(color: AppColors.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Clear'),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      widget.onApply(
                        _selectedType == 'ALL' ? null : _selectedType,
                        _cityController.text.trim().isEmpty
                            ? null
                            : _cityController.text.trim(),
                        _urgentOnly ? true : null,
                      );
                      Navigator.of(context).pop();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Apply Filters'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
