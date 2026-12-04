import 'package:flutter/material.dart';

import '../../../../app/dependency_injection.dart';
import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/components/app_loader.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import '../../domain/entities/job_detail.dart';
import '../../domain/repositories/jobs_repository.dart';

class JobDetailPage extends StatefulWidget {
  final String jobId;
  final bool initialIsSaved;
  final bool initialIsApplied;
  final JobsRepository? repository;

  const JobDetailPage({
    super.key,
    required this.jobId,
    this.initialIsSaved = false,
    this.initialIsApplied = false,
    this.repository,
  });

  @override
  State<JobDetailPage> createState() => _JobDetailPageState();
}

class _JobDetailPageState extends State<JobDetailPage> {
  JobsRepository? _repository;
  JobDetail? _job;
  bool _isLoading = true;
  String? _errorMessage;
  late bool _isSaved;
  late bool _isApplied;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    if (widget.repository != null) {
      _repository = widget.repository;
    } else if (DependencyInjection.isRegistered<JobsRepository>()) {
      _repository = DependencyInjection.get<JobsRepository>();
    }
    _isSaved = widget.initialIsSaved;
    _isApplied = widget.initialIsApplied;
    _loadJob();
  }

  Future<void> _loadJob() async {
    if (_repository == null) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Jobs service is unavailable.';
      });
      return;
    }
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final job = await _repository!.getJobDetail(widget.jobId);
      if (mounted) {
        setState(() {
          _job = job;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _toggleSave() async {
    if (_repository == null) return;
    setState(() => _isSaved = !_isSaved);
    try {
      if (_isSaved) {
        await _repository!.saveJob(widget.jobId);
        _showSnackBar('Job saved to your bookmarks');
      } else {
        await _repository!.unsaveJob(widget.jobId);
        _showSnackBar('Job removed from bookmarks');
      }
    } catch (_) {}
  }

  Future<void> _apply() async {
    if (_repository == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Apply for Position'),
        content: Text(
          'Submit your professional profile and credentials to ${_job?.hospitalName}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Submit Application'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isSubmitting = true);
    try {
      final success = await _repository!.applyToJob(widget.jobId);
      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _isApplied = true;
        });
        _showSnackBar(
          success
              ? 'Application submitted successfully!'
              : 'Applied successfully',
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        final msg = e.toString().contains('already')
            ? 'You have already applied for this job'
            : 'Could not apply: $e';
        _showSnackBar(msg);
      }
    }
  }

  void _showSnackBar(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(text), behavior: SnackBarBehavior.floating),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Job Details',
          style: AppTypography.titleLarge.copyWith(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(
              _isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
              color: _isSaved ? AppColors.primary : AppColors.textSecondary,
            ),
            onPressed: _toggleSave,
          ),
        ],
      ),
      body: _buildBody(),
      bottomNavigationBar: _job != null ? _buildBottomBar() : null,
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: AppLoader(label: 'Loading job details…'));
    }

    if (_errorMessage != null || _job == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 48,
              color: AppColors.error,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              _errorMessage ?? 'Job not found',
              style: AppTypography.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            ElevatedButton(onPressed: _loadJob, child: const Text('Retry')),
          ],
        ),
      );
    }

    final job = _job!;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0F5FF),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFD6E4FF)),
                      ),
                      child: const Icon(
                        Icons.local_hospital_rounded,
                        color: AppColors.primary,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            job.title,
                            style: AppTypography.titleMedium.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            job.hospitalName,
                            style: AppTypography.bodyMedium.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    if (job.isUrgent)
                      _chip(
                        'Urgent',
                        const Color(0xFFD32F2F),
                        const Color(0xFFFFEBEE),
                      ),
                    _chip(
                      job.jobTypeDisplay,
                      AppColors.primary,
                      const Color(0xFFE8F1FF),
                    ),
                    _chip(
                      '${job.shiftType} shift',
                      Colors.black87,
                      const Color(0xFFF0F0F0),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                const Divider(),
                const SizedBox(height: AppSpacing.sm),
                _infoRow(
                  Icons.location_on_outlined,
                  'Location',
                  job.locationLabel.isNotEmpty
                      ? job.locationLabel
                      : 'Not specified',
                ),
                _infoRow(
                  Icons.currency_rupee_rounded,
                  'Compensation',
                  job.salaryLabel,
                ),
                _infoRow(
                  Icons.work_outline_rounded,
                  'Experience Required',
                  '${job.experienceMinYears.toStringAsFixed(1)}+ years',
                ),
                _infoRow(
                  Icons.people_outline_rounded,
                  'Positions Available',
                  '${job.positions} vacancy',
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _detailSection('About the Role', job.description),
          if (job.responsibilities != null &&
              job.responsibilities!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            _detailSection('Key Responsibilities', job.responsibilities!),
          ],
          if (job.requirements != null && job.requirements!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            _detailSection('Requirements & Qualifications', job.requirements!),
          ],
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _detailSection(String title, String content) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTypography.titleSmall.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            content,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textPrimary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.textSecondary),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: AppTypography.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTypography.caption.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, Color textColor, Color bgColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: (_isApplied || _isSubmitting) ? null : _apply,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isApplied
                      ? const Color(0xFFE8F5E9)
                      : AppColors.primary,
                  foregroundColor: _isApplied
                      ? const Color(0xFF2E7D32)
                      : Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _isApplied
                                ? Icons.check_circle_rounded
                                : Icons.send_rounded,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _isApplied ? 'Application Submitted' : 'Apply Now',
                            style: AppTypography.labelLarge.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
