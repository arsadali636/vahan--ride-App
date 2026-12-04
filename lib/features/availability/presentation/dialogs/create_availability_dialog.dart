import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/components/app_text_field.dart';
import '../../../../design_system/components/primary_button.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import '../bloc/availability_bloc.dart';
import '../bloc/availability_event.dart';

class CreateAvailabilityDialog extends StatefulWidget {
  const CreateAvailabilityDialog({super.key});

  static Future<void> show(BuildContext context) {
    final bloc = context.read<AvailabilityBloc>();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => BlocProvider.value(
        value: bloc,
        child: const CreateAvailabilityDialog(),
      ),
    );
  }

  @override
  State<CreateAvailabilityDialog> createState() =>
      _CreateAvailabilityDialogState();
}

class _CreateAvailabilityDialogState extends State<CreateAvailabilityDialog> {
  final _formKey = GlobalKey<FormState>();
  String _selectedType = 'LOCUM';
  final _fromDateController = TextEditingController();
  final _untilDateController = TextEditingController();
  final _compController = TextEditingController();
  final _notesController = TextEditingController();

  final List<String> _types = const [
    'LOCUM',
    'VISITING',
    'TEMPORARY',
    'PART_TIME',
  ];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final future = now.add(const Duration(days: 7));
    _fromDateController.text =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    _untilDateController.text =
        '${future.year}-${future.month.toString().padLeft(2, '0')}-${future.day.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _fromDateController.dispose();
    _untilDateController.dispose();
    _compController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(TextEditingController controller) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        controller.text =
            '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      });
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final fromStr = _fromDateController.text.trim();
    final untilStr = _untilDateController.text.trim();

    final fromDate = DateTime.tryParse(fromStr);
    final untilDate = DateTime.tryParse(untilStr);
    if (fromDate != null && untilDate != null && untilDate.isBefore(fromDate)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Until date must be on or after From date'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    context.read<AvailabilityBloc>().add(
      AvailabilityCreateScheduleRequested(
        availabilityType: _selectedType,
        availableFrom: fromStr,
        availableUntil: untilStr,
        minimumCompensation: _compController.text.trim().isEmpty
            ? null
            : _compController.text.trim(),
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
      ),
    );

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(
        top: AppSpacing.md,
        left: AppSpacing.lg,
        right: AppSpacing.lg,
        bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.xl,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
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
                'Set Availability Schedule',
                style: AppTypography.titleMedium.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Specify the date window you are open for hospital duties and shifts',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<String>(
                initialValue: _selectedType,
                decoration: const InputDecoration(
                  labelText: 'Availability Type *',
                  border: OutlineInputBorder(),
                ),
                items: _types
                    .map(
                      (t) => DropdownMenuItem(
                        value: t,
                        child: Text(t.replaceAll('_', ' ')),
                      ),
                    )
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedType = val);
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => _selectDate(_fromDateController),
                      child: IgnorePointer(
                        child: AppTextField(
                          controller: _fromDateController,
                          label: 'From Date *',
                          hint: 'YYYY-MM-DD',
                          suffixIcon: const Icon(
                            Icons.calendar_today_rounded,
                            size: 18,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: InkWell(
                      onTap: () => _selectDate(_untilDateController),
                      child: IgnorePointer(
                        child: AppTextField(
                          controller: _untilDateController,
                          label: 'Until Date *',
                          hint: 'YYYY-MM-DD',
                          suffixIcon: const Icon(
                            Icons.calendar_today_rounded,
                            size: 18,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              AppTextField(
                controller: _compController,
                label: 'Minimum Compensation (INR)',
                hint: 'e.g. 8000',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: AppSpacing.sm),
              AppTextField(
                controller: _notesController,
                label: 'Notes / Conditions',
                hint: 'e.g. Night shifts preferred, ICU coverage',
                maxLines: 2,
              ),
              const SizedBox(height: AppSpacing.lg),
              PrimaryButton(label: 'Create Availability', onPressed: _submit),
            ],
          ),
        ),
      ),
    );
  }
}
