import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/components/app_text_field.dart';
import '../../../../design_system/components/primary_button.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import '../bloc/cme_bloc.dart';
import '../bloc/cme_event.dart';

class LogCmeDialog extends StatefulWidget {
  const LogCmeDialog({super.key});

  static Future<void> show(BuildContext context) {
    final bloc = context.read<CmeBloc>();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) =>
          BlocProvider.value(value: bloc, child: const LogCmeDialog()),
    );
  }

  @override
  State<LogCmeDialog> createState() => _LogCmeDialogState();
}

class _LogCmeDialogState extends State<LogCmeDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _providerController = TextEditingController();
  final _creditsController = TextEditingController();
  final _dateController = TextEditingController();

  Uint8List? _fileBytes;
  String? _fileName;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _dateController.text =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _providerController.dispose();
    _creditsController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _pickCertificate() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
      );
      if (picked != null) {
        final bytes = await picked.readAsBytes();
        setState(() {
          _fileBytes = bytes;
          _fileName = picked.name;
        });
      }
    } catch (_) {
      // Ignored or unsupported environment
    }
  }

  Future<void> _selectDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(2000),
      lastDate: now,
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

    final title = _titleController.text.trim();
    final provider = _providerController.text.trim().isEmpty
        ? null
        : _providerController.text.trim();
    final credits = double.tryParse(_creditsController.text.trim()) ?? 0.0;
    final date = _dateController.text.trim();

    if (_fileBytes != null && _fileName != null) {
      context.read<CmeBloc>().add(
        CmeUploadAndLogRequested(
          title: title,
          credits: credits,
          completionDate: date,
          provider: provider,
          bytes: _fileBytes!,
          filename: _fileName!,
          contentType: _fileName!.endsWith('.png') ? 'image/png' : 'image/jpeg',
        ),
      );
    } else {
      context.read<CmeBloc>().add(
        CmeLogRequested(
          title: title,
          credits: credits,
          completionDate: date,
          provider: provider,
        ),
      );
    }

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
                'Log CME Activity',
                style: AppTypography.titleMedium.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Add continuing medical education credits and optional certificates',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                controller: _titleController,
                label: 'Activity / Course Title *',
                hint: 'e.g. Advanced Cardiac Life Support',
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Title is required'
                    : null,
              ),
              const SizedBox(height: AppSpacing.sm),
              AppTextField(
                controller: _providerController,
                label: 'Accredited Provider',
                hint: 'e.g. IMA, AIIMS, Royal College',
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      controller: _creditsController,
                      label: 'Credits *',
                      hint: 'e.g. 3.5',
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Credits required';
                        }
                        final n = double.tryParse(v.trim());
                        if (n == null || n <= 0) return 'Invalid credits';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: InkWell(
                      onTap: _selectDate,
                      child: IgnorePointer(
                        child: AppTextField(
                          controller: _dateController,
                          label: 'Completion Date *',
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
              const SizedBox(height: AppSpacing.md),
              InkWell(
                onTap: _pickCertificate,
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    border: Border.all(color: AppColors.border),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _fileName != null
                            ? Icons.check_circle_rounded
                            : Icons.attach_file_rounded,
                        color: _fileName != null
                            ? AppColors.success
                            : AppColors.primary,
                        size: 22,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          _fileName ?? 'Attach Certificate (JPEG/PNG, max 5MB)',
                          style: AppTypography.bodySmall.copyWith(
                            color: _fileName != null
                                ? AppColors.textPrimary
                                : AppColors.textSecondary,
                            fontWeight: _fileName != null
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (_fileName != null)
                        IconButton(
                          icon: const Icon(Icons.close_rounded, size: 18),
                          onPressed: () {
                            setState(() {
                              _fileBytes = null;
                              _fileName = null;
                            });
                          },
                          constraints: const BoxConstraints(),
                          padding: EdgeInsets.zero,
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              PrimaryButton(label: 'Save CME Credit', onPressed: _submit),
            ],
          ),
        ),
      ),
    );
  }
}
