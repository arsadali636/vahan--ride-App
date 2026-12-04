import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import '../../../professional_identity/presentation/utils/specialty_resolver.dart';
import '../../domain/entities/shift_requirement.dart';
import '../bloc/availability_bloc.dart';
import '../bloc/availability_event.dart';

class CreateShiftRequirementDialog extends StatefulWidget {
  const CreateShiftRequirementDialog({super.key});

  static Future<void> show(BuildContext context) {
    final bloc = context.read<AvailabilityBloc>();
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: const CreateShiftRequirementDialog(),
      ),
    );
  }

  @override
  State<CreateShiftRequirementDialog> createState() =>
      _CreateShiftRequirementDialogState();
}

class _CreateShiftRequirementDialogState
    extends State<CreateShiftRequirementDialog> {
  final _formKey = GlobalKey<FormState>();

  late String _selectedSpecialtyId;
  late final TextEditingController _dateController;
  late final TextEditingController _startTimeController;
  late final TextEditingController _endTimeController;
  late final TextEditingController _cityController;
  late final TextEditingController _stateController;
  late final TextEditingController _compensationController;
  late final TextEditingController _doctorsRequiredController;
  late final TextEditingController _notesController;
  String _urgency = 'NORMAL';

  @override
  void initState() {
    super.initState();
    _selectedSpecialtyId = kSpecialtyMap.keys.first;

    final tomorrow = DateTime.now().add(const Duration(days: 1));
    _dateController = TextEditingController(
      text:
          '${tomorrow.year}-${tomorrow.month.toString().padLeft(2, '0')}-${tomorrow.day.toString().padLeft(2, '0')}',
    );
    _startTimeController = TextEditingController(text: '09:00:00');
    _endTimeController = TextEditingController(text: '17:00:00');
    _cityController = TextEditingController(text: 'Mumbai');
    _stateController = TextEditingController(text: 'Maharashtra');
    _compensationController = TextEditingController(text: '12000');
    _doctorsRequiredController = TextEditingController(text: '1');
    _notesController = TextEditingController();
  }

  @override
  void dispose() {
    _dateController.dispose();
    _startTimeController.dispose();
    _endTimeController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _compensationController.dispose();
    _doctorsRequiredController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  String _normalizeTime(String raw) {
    final trimmed = raw.trim();
    if (RegExp(r'^\d{1,2}:\d{2}$').hasMatch(trimmed)) {
      final parts = trimmed.split(':');
      final h = parts[0].padLeft(2, '0');
      final m = parts[1].padLeft(2, '0');
      return '$h:$m:00';
    }
    if (RegExp(r'^\d{1,2}:\d{2}:\d{2}$').hasMatch(trimmed)) {
      final parts = trimmed.split(':');
      final h = parts[0].padLeft(2, '0');
      final m = parts[1].padLeft(2, '0');
      final s = parts[2].padLeft(2, '0');
      return '$h:$m:$s';
    }
    return trimmed;
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _dateController.text =
            '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      });
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final requirement = ShiftRequirement(
      id: '',
      hospitalId: '',
      specialtyId: _selectedSpecialtyId,
      requirementDate: _dateController.text.trim(),
      startTime: _normalizeTime(_startTimeController.text),
      endTime: _normalizeTime(_endTimeController.text),
      city: _cityController.text.trim(),
      state: _stateController.text.trim(),
      compensation: _compensationController.text.trim(),
      currency: 'INR',
      doctorsRequired:
          int.tryParse(_doctorsRequiredController.text.trim()) ?? 1,
      urgency: _urgency,
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
      createdAt: '',
    );

    context.read<AvailabilityBloc>().add(
      ShiftRequirementPostRequested(requirement),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500, maxHeight: 680),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Post Shift Requirement',
                      style: AppTypography.titleLarge.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Partner hospitals can request doctors for urgent, locum or visiting shifts.',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const Divider(height: 24),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Specialty
                        DropdownButtonFormField<String>(
                          initialValue: _selectedSpecialtyId,
                          decoration: const InputDecoration(
                            labelText: 'Specialty *',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.medical_services_outlined),
                          ),
                          items: kSpecialtyMap.entries
                              .map(
                                (e) => DropdownMenuItem(
                                  value: e.key,
                                  child: Text(e.value),
                                ),
                              )
                              .toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _selectedSpecialtyId = val);
                            }
                          },
                        ),
                        const SizedBox(height: AppSpacing.md),

                        // Date
                        TextFormField(
                          controller: _dateController,
                          readOnly: true,
                          onTap: _pickDate,
                          decoration: const InputDecoration(
                            labelText: 'Requirement Date (YYYY-MM-DD) *',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.calendar_today_outlined),
                            suffixIcon: Icon(Icons.arrow_drop_down),
                          ),
                          validator: (v) =>
                              v == null || v.trim().isEmpty ? 'Required' : null,
                        ),
                        const SizedBox(height: AppSpacing.md),

                        // Time row
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _startTimeController,
                                decoration: const InputDecoration(
                                  labelText: 'Start (HH:MM:SS) *',
                                  border: OutlineInputBorder(),
                                  prefixIcon: Icon(Icons.access_time_rounded),
                                ),
                                validator: (v) => v == null || v.trim().isEmpty
                                    ? 'Required'
                                    : null,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: TextFormField(
                                controller: _endTimeController,
                                decoration: const InputDecoration(
                                  labelText: 'End (HH:MM:SS) *',
                                  border: OutlineInputBorder(),
                                  prefixIcon: Icon(Icons.access_time_rounded),
                                ),
                                validator: (v) => v == null || v.trim().isEmpty
                                    ? 'Required'
                                    : null,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),

                        // City & State
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _cityController,
                                decoration: const InputDecoration(
                                  labelText: 'City *',
                                  border: OutlineInputBorder(),
                                  prefixIcon: Icon(
                                    Icons.location_city_outlined,
                                  ),
                                ),
                                validator: (v) => v == null || v.trim().isEmpty
                                    ? 'Required'
                                    : null,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: TextFormField(
                                controller: _stateController,
                                decoration: const InputDecoration(
                                  labelText: 'State *',
                                  border: OutlineInputBorder(),
                                ),
                                validator: (v) => v == null || v.trim().isEmpty
                                    ? 'Required'
                                    : null,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),

                        // Compensation & Doctors Required
                        Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: TextFormField(
                                controller: _compensationController,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Compensation (₹) *',
                                  border: OutlineInputBorder(),
                                  prefixText: '₹ ',
                                ),
                                validator: (v) => v == null || v.trim().isEmpty
                                    ? 'Required'
                                    : null,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              flex: 2,
                              child: TextFormField(
                                controller: _doctorsRequiredController,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Doctors Needed *',
                                  border: OutlineInputBorder(),
                                ),
                                validator: (v) => v == null || v.trim().isEmpty
                                    ? 'Required'
                                    : null,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),

                        // Urgency
                        DropdownButtonFormField<String>(
                          initialValue: _urgency,
                          decoration: const InputDecoration(
                            labelText: 'Urgency Level',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.priority_high_rounded),
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'NORMAL',
                              child: Text('Normal Priority'),
                            ),
                            DropdownMenuItem(
                              value: 'URGENT',
                              child: Text('Urgent (Within 48h)'),
                            ),
                            DropdownMenuItem(
                              value: 'IMMEDIATE',
                              child: Text('Immediate (Emergency)'),
                            ),
                          ],
                          onChanged: (val) {
                            if (val != null) setState(() => _urgency = val);
                          },
                        ),
                        const SizedBox(height: AppSpacing.md),

                        // Notes
                        TextFormField(
                          controller: _notesController,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Notes / Specific Requirements',
                            hintText:
                                'e.g. ICU experience preferred, night shift duty',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancel'),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    ElevatedButton(
                      onPressed: _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                      ),
                      child: const Text('Post Shift'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
