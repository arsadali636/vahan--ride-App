import 'package:flutter/material.dart';

import '../../../../design_system/components/app_dialog.dart';
import '../../../../design_system/components/app_text_field.dart';
import '../../../../design_system/components/outline_button.dart';
import '../../../../design_system/components/primary_button.dart';
import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/spacing/app_spacing.dart';

/// Draft representation of a new hospital affiliation to be submitted.
class DoctorAffiliationDraft {
  final String hospitalName;
  final String role;
  final String? startDate;
  final String? endDate;
  final bool isCurrent;

  const DoctorAffiliationDraft({
    required this.hospitalName,
    required this.role,
    this.startDate,
    this.endDate,
    this.isCurrent = false,
  });
}

/// Dialog collecting a new hospital affiliation entry.
class AddAffiliationDialog extends StatefulWidget {
  const AddAffiliationDialog({super.key});

  @override
  State<AddAffiliationDialog> createState() => _AddAffiliationDialogState();
}

class _AddAffiliationDialogState extends State<AddAffiliationDialog> {
  final _formKey = GlobalKey<FormState>();
  final _hospitalName = TextEditingController();
  final _role = TextEditingController();
  final _startDate = TextEditingController();
  final _endDate = TextEditingController();
  bool _isCurrent = true;

  @override
  void dispose() {
    _hospitalName.dispose();
    _role.dispose();
    _startDate.dispose();
    _endDate.dispose();
    super.dispose();
  }

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'Required' : null;

  String? _validateDate(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final match = RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value.trim());
    return match ? null : 'Use YYYY-MM-DD';
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      DoctorAffiliationDraft(
        hospitalName: _hospitalName.text.trim(),
        role: _role.text.trim(),
        startDate: _startDate.text.trim().isEmpty
            ? null
            : _startDate.text.trim(),
        endDate: _isCurrent || _endDate.text.trim().isEmpty
            ? null
            : _endDate.text.trim(),
        isCurrent: _isCurrent,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: 'Hospital / Healthcare facility *',
            hint: 'e.g. Kailash Hospital, Noida',
            controller: _hospitalName,
            validator: _required,
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: 'Designation / Role *',
            hint: 'e.g. Consultant Physician',
            controller: _role,
            validator: _required,
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: 'Start date',
            hint: 'YYYY-MM-DD',
            controller: _startDate,
            validator: _validateDate,
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: 'End date',
            hint: 'YYYY-MM-DD (omit if current)',
            controller: _endDate,
            validator: _validateDate,
            enabled: !_isCurrent,
          ),
          const SizedBox(height: AppSpacing.sm),
          SwitchListTile(
            value: _isCurrent,
            onChanged: (value) => setState(() => _isCurrent = value),
            title: const Text(
              'Currently affiliated',
              style: TextStyle(fontSize: 15),
            ),
            contentPadding: EdgeInsets.zero,
            activeTrackColor: AppColors.primary,
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OutlineButton(
                label: 'Cancel',
                onPressed: () => Navigator.of(context).pop(),
              ),
              const SizedBox(width: AppSpacing.sm),
              PrimaryButton(label: 'Save', onPressed: _submit),
            ],
          ),
        ],
      ),
    );
  }
}

/// Shows the dialog and resolves the [DoctorAffiliationDraft] (or null if dismissed).
Future<DoctorAffiliationDraft?> showAddAffiliationDialog(BuildContext context) {
  return AppDialog.show<DoctorAffiliationDraft>(
    context: context,
    title: 'Add hospital affiliation',
    icon: Icons.local_hospital_outlined,
    content: const AddAffiliationDialog(),
  );
}
