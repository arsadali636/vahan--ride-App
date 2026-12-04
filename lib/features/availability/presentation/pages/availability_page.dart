import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/dependency_injection.dart';
import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/components/app_empty_view.dart';
import '../../../../design_system/components/app_error_view.dart';
import '../../../../design_system/components/app_loader.dart';
import '../../../../design_system/components/app_text_field.dart';
import '../../../../design_system/components/primary_button.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import '../../../professional_identity/presentation/utils/specialty_resolver.dart';
import '../../domain/entities/availability_item.dart';
import '../../domain/entities/shift_request.dart';
import '../../domain/entities/shift_requirement.dart';
import '../bloc/availability_bloc.dart';
import '../bloc/availability_event.dart';
import '../bloc/availability_state.dart';
import '../dialogs/create_availability_dialog.dart';
import '../dialogs/create_shift_requirement_dialog.dart';

class AvailabilityPage extends StatelessWidget {
  final AvailabilityBloc? bloc;
  final int? initialTab;

  const AvailabilityPage({super.key, this.bloc, this.initialTab});

  @override
  Widget build(BuildContext context) {
    if (bloc != null) {
      return BlocProvider<AvailabilityBloc>.value(
        value: bloc!,
        child: _AvailabilityBody(initialTab: initialTab),
      );
    }
    if (!DependencyInjection.isRegistered<AvailabilityBloc>()) {
      return const Scaffold(body: Center(child: Text('Availability')));
    }
    return BlocProvider<AvailabilityBloc>(
      create: (_) => DependencyInjection.get<AvailabilityBloc>(),
      child: _AvailabilityBody(initialTab: initialTab),
    );
  }
}

class _AvailabilityBody extends StatefulWidget {
  final int? initialTab;

  const _AvailabilityBody({this.initialTab});

  @override
  State<_AvailabilityBody> createState() => _AvailabilityBodyState();
}

class _AvailabilityBodyState extends State<_AvailabilityBody>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    final tab = widget.initialTab ?? 0;
    final initialIndex = (tab >= 0 && tab < 3) ? tab : 0;
    _tabController = TabController(
      length: 3,
      vsync: this,
      initialIndex: initialIndex,
    );
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        context.read<AvailabilityBloc>().add(
          AvailabilityTabChanged(_tabController.index),
        );
      }
    });
    context.read<AvailabilityBloc>().add(const AvailabilityLoadRequested());
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showFilterSheet(BuildContext context, AvailabilityState state) {
    final bloc = context.read<AvailabilityBloc>();
    String? tempType = state.filterAvailabilityType;
    String? tempUrgency = state.filterUrgency;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: AppSpacing.lg,
                right: AppSpacing.lg,
                top: AppSpacing.lg,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + AppSpacing.lg,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Filter Availability',
                        style: AppTypography.titleMedium.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.of(ctx).pop(),
                      ),
                    ],
                  ),
                  const Divider(),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Availability Type',
                    style: AppTypography.bodySmall.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  DropdownButtonFormField<String?>(
                    initialValue: tempType,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                    items: const [
                      DropdownMenuItem(value: null, child: Text('All Types')),
                      DropdownMenuItem(value: 'LOCUM', child: Text('Locum')),
                      DropdownMenuItem(
                        value: 'VISITING',
                        child: Text('Visiting'),
                      ),
                      DropdownMenuItem(
                        value: 'FULL_TIME',
                        child: Text('Full Time'),
                      ),
                    ],
                    onChanged: (val) => setModalState(() => tempType = val),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Urgency (Shifts)',
                    style: AppTypography.bodySmall.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  DropdownButtonFormField<String?>(
                    initialValue: tempUrgency,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                    items: const [
                      DropdownMenuItem(value: null, child: Text('All')),
                      DropdownMenuItem(value: 'NORMAL', child: Text('Normal')),
                      DropdownMenuItem(value: 'URGENT', child: Text('Urgent')),
                      DropdownMenuItem(
                        value: 'IMMEDIATE',
                        child: Text('Immediate'),
                      ),
                    ],
                    onChanged: (val) => setModalState(() => tempUrgency = val),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            bloc.add(
                              const AvailabilityFilterChanged(
                                availabilityType: null,
                                urgency: null,
                              ),
                            );
                            Navigator.of(ctx).pop();
                          },
                          child: const Text('Reset'),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () {
                            bloc.add(
                              AvailabilityFilterChanged(
                                availabilityType: tempType,
                                urgency: tempUrgency,
                              ),
                            );
                            Navigator.of(ctx).pop();
                          },
                          child: const Text('Apply Filter'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Availability & Shifts'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list_rounded),
            tooltip: 'Filter',
            onPressed: () {
              final state = context.read<AvailabilityBloc>().state;
              _showFilterSheet(context, state);
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: BlocBuilder<AvailabilityBloc, AvailabilityState>(
            buildWhen: (prev, curr) =>
                prev.availableDoctors.length != curr.availableDoctors.length ||
                prev.shiftRequirements.length !=
                    curr.shiftRequirements.length ||
                prev.availabilities.length != curr.availabilities.length,
            builder: (context, state) {
              return TabBar(
                controller: _tabController,
                labelColor: AppColors.primary,
                unselectedLabelColor: AppColors.textSecondary,
                indicatorColor: AppColors.primary,
                indicatorWeight: 3,
                tabs: [
                  Tab(
                    text:
                        'Doctor Availability (${state.availableDoctors.length})',
                  ),
                  Tab(
                    text:
                        'Shift Requirements (${state.shiftRequirements.length})',
                  ),
                  const Tab(text: 'My Posts'),
                ],
              );
            },
          ),
        ),
      ),
      body: BlocConsumer<AvailabilityBloc, AvailabilityState>(
        listener: (context, state) {
          if (state.status == AvailabilityStatus.success &&
              state.message != null) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(state.message!),
                  backgroundColor: AppColors.success,
                ),
              );
          } else if (state.status == AvailabilityStatus.failure &&
              state.failure != null) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(state.failure!.message),
                  backgroundColor: AppColors.error,
                ),
              );
          } else if (state.message != null &&
              state.status != AvailabilityStatus.failure) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(state.message!),
                  backgroundColor: AppColors.primary,
                ),
              );
          }
        },
        builder: (context, state) {
          if (state.isLoading &&
              state.availabilities.isEmpty &&
              state.availableDoctors.isEmpty &&
              state.shiftRequirements.isEmpty) {
            return const AppLoader(label: 'Loading availability & shifts…');
          }

          if (state.status == AvailabilityStatus.failure &&
              state.availabilities.isEmpty &&
              state.availableDoctors.isEmpty &&
              state.shiftRequirements.isEmpty) {
            return AppErrorView(
              title: 'Could not load availability',
              message: state.failure?.message,
              onRetry: () => context.read<AvailabilityBloc>().add(
                const AvailabilityLoadRequested(),
              ),
            );
          }

          return Column(
            children: [
              // Header Action Bar matching Web App ("+ Post Availability" & "🏥 Post Shift Requirement")
              _AvailabilityActionBar(
                onPostAvailability: () =>
                    CreateAvailabilityDialog.show(context),
                onPostShiftRequirement: () =>
                    CreateShiftRequirementDialog.show(context),
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _DoctorAvailabilityTabView(state: state),
                    _ShiftRequestsTabView(state: state),
                    _MyPostsTabView(state: state),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _AvailabilityActionBar extends StatelessWidget {
  final VoidCallback onPostAvailability;
  final VoidCallback onPostShiftRequirement;

  const _AvailabilityActionBar({
    required this.onPostAvailability,
    required this.onPostShiftRequirement,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              icon: const Icon(Icons.add_rounded, size: 16),
              label: const Text(
                'Post Availability',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: onPostAvailability,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: OutlinedButton.icon(
              icon: const Icon(Icons.local_hospital_outlined, size: 16),
              label: const Text(
                'Post Shift Req',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
                padding: const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: onPostShiftRequirement,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// TAB 0: DOCTOR AVAILABILITY (Available Doctors matching Web App Screenshot 5)
// ---------------------------------------------------------------------------
class _DoctorAvailabilityTabView extends StatelessWidget {
  final AvailabilityState state;

  const _DoctorAvailabilityTabView({required this.state});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        context.read<AvailabilityBloc>().add(const AvailabilityLoadRequested());
      },
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Available Doctors',
                style: AppTypography.titleMedium.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${state.availableDoctors.length} available',
                  style: AppTypography.bodySmall.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          if (state.availableDoctors.isEmpty)
            AppEmptyView(
              title: 'No available doctors found',
              message:
                  'No doctors currently listed for locum or visiting duty in your area.',
              icon: Icons.person_search_outlined,
            )
          else
            ...state.availableDoctors.map(
              (doc) => _AvailableDoctorCard(
                doctor: doc,
                isRequested: state.requestedDoctorIds.contains(
                  doc['id']?.toString() ?? '',
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _AvailableDoctorCard extends StatelessWidget {
  final Map<String, dynamic> doctor;
  final bool isRequested;

  const _AvailableDoctorCard({required this.doctor, required this.isRequested});

  Color _getAvatarColor(String? colorStr, String id) {
    if (colorStr != null && colorStr.isNotEmpty) {
      final hex = colorStr.replaceAll('#', '');
      if (hex.length == 6) {
        final val = int.tryParse('FF$hex', radix: 16);
        if (val != null) return Color(val);
      }
    }
    final colors = [
      const Color(0xFFE65100),
      const Color(0xFFC2185B),
      const Color(0xFF7B1FA2),
      const Color(0xFF0066FF),
      const Color(0xFF00897B),
    ];
    final hash = id.codeUnits.fold(0, (prev, elem) => prev + elem);
    return colors[hash % colors.length];
  }

  void _showRequestConfirmation(BuildContext context) {
    final id = doctor['id']?.toString() ?? '';
    final name = doctor['full_name'] as String? ?? 'Doctor';
    final availType = doctor['availability_type'] as String? ?? 'Locum';
    final dateRange = doctor['date_range'] as String? ?? '';
    final minComp = doctor['minimum_compensation'] as String? ?? '';
    final city = doctor['city'] as String? ?? '';
    final slots =
        (doctor['slots'] as List?)?.map((s) => s.toString()).toList() ?? [];
    final messageController = TextEditingController(
      text:
          'Hi $name, I would like to request your availability for locum duty.',
    );

    showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: _getAvatarColor(doctor['color'] as String?, id),
              child: Text(
                doctor['initials'] as String? ?? 'DR',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: AppTypography.titleMedium.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    availType,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (dateRange.isNotEmpty) ...[
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 14,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        dateRange,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
              ],
              if (city.isNotEmpty) ...[
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 14,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      city,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
              ],
              if (minComp.isNotEmpty) ...[
                Row(
                  children: [
                    const Icon(
                      Icons.currency_rupee,
                      size: 14,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      minComp,
                      style: AppTypography.bodySmall.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
              ],
              if (slots.isNotEmpty &&
                  slots.first != 'No specific slots listed') ...[
                const SizedBox(height: 4),
                Text(
                  'Available Slot:',
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    slots.first,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
              const Divider(),
              const SizedBox(height: 6),
              Text(
                'Message / Notes:',
                style: AppTypography.labelSmall.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: messageController,
                maxLines: 3,
                style: const TextStyle(fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'Add details or requirements...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: const EdgeInsets.all(10),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () {
              Navigator.of(dialogCtx).pop();
              context.read<AvailabilityBloc>().add(
                DoctorAvailabilityRequestSent(doctorId: id, doctorName: name),
              );
            },
            child: const Text('Send Request'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final id = doctor['id']?.toString() ?? '';
    final name =
        doctor['full_name'] as String? ??
        doctor['user_name'] as String? ??
        'Dr. Doctor';
    final headline = doctor['headline'] as String? ?? '';
    final city = doctor['city'] as String? ?? doctor['state'] as String? ?? '';
    final specialtyRaw =
        doctor['primary_specialization_id'] as String? ??
        doctor['specialty'] as String?;
    final specialty = resolveSpecialty(specialtyRaw, headline: headline);

    final availabilityType = doctor['availability_type'] as String? ?? 'Locum';
    final dateRange = doctor['date_range'] as String? ?? '';
    final minComp = doctor['minimum_compensation'] as String? ?? '';
    final radius = doctor['radius'] as String? ?? '';
    final status = doctor['status'] as String? ?? '';
    final slots =
        (doctor['slots'] as List?)?.map((s) => s.toString()).toList() ?? [];
    final isMe = doctor['is_me'] == true;

    final initials = (doctor['initials'] as String?)?.isNotEmpty == true
        ? doctor['initials'] as String
        : () {
            final parts = name.replaceAll('Dr.', '').trim().split(' ');
            return parts.length >= 2
                ? '${parts[0][0]}${parts[1][0]}'.toUpperCase()
                : (parts.isNotEmpty && parts[0].isNotEmpty
                      ? parts[0][0].toUpperCase()
                      : 'DR');
          }();

    final avatarColor = _getAvatarColor(doctor['color'] as String?, id);

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: avatarColor,
                child: Text(
                  initials,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: AppTypography.titleMedium.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      dateRange.isNotEmpty
                          ? '$availabilityType · $dateRange'
                          : '$availabilityType • ${specialty.isNotEmpty ? specialty : 'Specialist'}',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              if (isMe)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Text(
                    'You',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                )
              else if (isRequested)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check, size: 14, color: AppColors.success),
                      SizedBox(width: 4),
                      Text(
                        'Requested',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.success,
                        ),
                      ),
                    ],
                  ),
                )
              else
                ElevatedButton(
                  onPressed: () => _showRequestConfirmation(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    minimumSize: const Size(80, 36),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: const Text('Request'),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              if (city.isNotEmpty)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 14,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      city,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              if (minComp.isNotEmpty)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.currency_rupee,
                      size: 14,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      minComp,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              if (radius.isNotEmpty)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.near_me_outlined,
                      size: 14,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      radius,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              if (status.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    status,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          if (slots.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: slots.map((slot) {
                final isNoSlot = slot == 'No specific slots listed';
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isNoSlot
                        ? AppColors.border.withValues(alpha: 0.3)
                        : AppColors.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: isNoSlot
                          ? AppColors.border
                          : AppColors.primary.withValues(alpha: 0.3),
                      width: 0.5,
                    ),
                  ),
                  child: Text(
                    slot,
                    style: TextStyle(
                      fontSize: 11,
                      color: isNoSlot
                          ? AppColors.textSecondary
                          : AppColors.primary,
                      fontWeight: isNoSlot
                          ? FontWeight.normal
                          : FontWeight.w600,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// TAB 1: SHIFT REQUESTS & REQUIREMENTS (Incoming requests & open shifts)
// ---------------------------------------------------------------------------
class _ShiftRequestsTabView extends StatelessWidget {
  final AvailabilityState state;

  const _ShiftRequestsTabView({required this.state});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        context.read<AvailabilityBloc>().add(const AvailabilityLoadRequested());
      },
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          if (state.shiftRequests.isNotEmpty) ...[
            Text(
              'Incoming Requests (${state.shiftRequests.length})',
              style: AppTypography.titleMedium.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            ...state.shiftRequests.map(
              (req) => _IncomingShiftRequestCard(request: req),
            ),
            const SizedBox(height: AppSpacing.lg),
            const Divider(),
            const SizedBox(height: AppSpacing.md),
          ],
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Open Shift Requirements',
                style: AppTypography.titleMedium.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${state.shiftRequirements.length} shifts',
                  style: AppTypography.bodySmall.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          if (state.shiftRequirements.isEmpty)
            AppEmptyView(
              title: 'No shift requirements found',
              message:
                  'Hospitals will post urgent or scheduled shift openings here.',
              icon: Icons.local_hospital_outlined,
            )
          else
            ...state.shiftRequirements.map(
              (shift) => _ShiftRequirementItemCard(
                shift: shift,
                isApplied: state.appliedShiftIds.contains(shift.id),
              ),
            ),
        ],
      ),
    );
  }
}

class _ShiftRequirementItemCard extends StatelessWidget {
  final ShiftRequirement shift;
  final bool isApplied;

  const _ShiftRequirementItemCard({
    required this.shift,
    required this.isApplied,
  });

  @override
  Widget build(BuildContext context) {
    final specialtyTitle = resolveSpecialty(shift.specialtyId);
    final isUrgent = shift.urgency == 'URGENT' || shift.urgency == 'IMMEDIATE';

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isUrgent
              ? AppColors.error.withValues(alpha: 0.3)
              : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  specialtyTitle.isNotEmpty
                      ? '$specialtyTitle Requirement'
                      : 'Hospital Shift Requirement',
                  style: AppTypography.titleMedium.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isUrgent
                      ? AppColors.error.withValues(alpha: 0.12)
                      : AppColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  shift.urgency,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: isUrgent ? AppColors.error : AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Date: ${shift.requirementDate} • ${shift.timeLabel}',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              if (shift.locationLabel.isNotEmpty) ...[
                const Icon(
                  Icons.location_on_outlined,
                  size: 14,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 2),
                Text(
                  shift.locationLabel,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
              ],
              const Icon(
                Icons.people_outline,
                size: 14,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 2),
              Text(
                '${shift.doctorsRequired} doctor(s) required',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Compensation: ₹${shift.compensation} ${shift.currency}',
            style: AppTypography.bodyMedium.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          if (shift.notes != null && shift.notes!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              shift.notes!,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: Alignment.centerRight,
            child: isApplied
                ? Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check, size: 14, color: AppColors.success),
                        SizedBox(width: 4),
                        Text(
                          'Applied',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.success,
                          ),
                        ),
                      ],
                    ),
                  )
                : ElevatedButton(
                    onPressed: () {
                      context.read<AvailabilityBloc>().add(
                        ShiftRequirementApplyRequested(shift.id),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      minimumSize: const Size(110, 36),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: const Text('Apply for Shift'),
                  ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// TAB 2: MY POSTS (Doctor's Own Availability, Calendar, Slots & Preferences)
// ---------------------------------------------------------------------------
class _MyPostsTabView extends StatelessWidget {
  final AvailabilityState state;

  const _MyPostsTabView({required this.state});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        context.read<AvailabilityBloc>().add(const AvailabilityLoadRequested());
      },
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          // Professional Status Card
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.event_available_rounded,
                    color: AppColors.success,
                    size: 26,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Available for Locum',
                        style: AppTypography.bodyLarge.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Your calendar is open for hospital shift matching',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Availability Calendar Card
          _CalendarCard(availabilities: state.availabilities),
          const SizedBox(height: AppSpacing.md),

          PrimaryButton(
            label: 'Set / Update Availability',
            icon: Icons.add_rounded,
            onPressed: () => CreateAvailabilityDialog.show(context),
          ),
          const SizedBox(height: AppSpacing.lg),

          Text(
            'Active Schedules (${state.availabilities.length})',
            style: AppTypography.titleMedium.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),

          if (state.availabilities.isEmpty)
            AppEmptyView(
              title: 'No availability schedules yet',
              message:
                  'Set your available dates so hospitals can match shifts to your calendar.',
              icon: Icons.calendar_month_outlined,
            )
          else
            ...state.availabilities.map(
              (item) => _ScheduleItemCard(item: item),
            ),

          const SizedBox(height: AppSpacing.lg),
          const Divider(),
          const SizedBox(height: AppSpacing.md),

          // Incoming Shift Requests Section
          Text(
            'Incoming Shift Requests (${state.shiftRequests.length})',
            style: AppTypography.titleMedium.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (state.shiftRequests.isEmpty)
            Text(
              'No direct incoming hospital requests at this time.',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            )
          else
            ...state.shiftRequests.map(
              (req) => _IncomingShiftRequestCard(request: req),
            ),

          const SizedBox(height: AppSpacing.lg),
          const Divider(),
          const SizedBox(height: AppSpacing.md),

          // Preferences section
          _AvailabilityPreferencesSection(state: state),
        ],
      ),
    );
  }
}

class _CalendarCard extends StatelessWidget {
  final List<AvailabilityItem> availabilities;

  const _CalendarCard({required this.availabilities});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final firstWeekday = DateTime(now.year, now.month, 1).weekday % 7;

    final availableDays = <int>{};
    for (final a in availabilities) {
      final from = DateTime.tryParse(a.availableFrom);
      final until = DateTime.tryParse(a.availableUntil);
      if (from != null && until != null) {
        for (var day = 1; day <= daysInMonth; day++) {
          final current = DateTime(now.year, now.month, day);
          if (!current.isBefore(from) && !current.isAfter(until)) {
            availableDays.add(day);
          }
        }
      }
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${_monthName(now.month)} ${now.year}',
                style: AppTypography.titleMedium.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const Row(
                children: [
                  Icon(
                    Icons.chevron_left_rounded,
                    color: AppColors.textSecondary,
                  ),
                  SizedBox(width: 8),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: const [
              _DayHeader('Sun'),
              _DayHeader('Mon'),
              _DayHeader('Tue'),
              _DayHeader('Wed'),
              _DayHeader('Thu'),
              _DayHeader('Fri'),
              _DayHeader('Sat'),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: firstWeekday + daysInMonth,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
            ),
            itemBuilder: (context, index) {
              if (index < firstWeekday) return const SizedBox.shrink();
              final day = index - firstWeekday + 1;
              final isAvailable = availableDays.contains(day);

              return Container(
                decoration: BoxDecoration(
                  color: isAvailable
                      ? AppColors.primary.withValues(alpha: 0.15)
                      : Colors.transparent,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  '$day',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: isAvailable
                        ? FontWeight.bold
                        : FontWeight.normal,
                    color: isAvailable
                        ? AppColors.primary
                        : AppColors.textPrimary,
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          const Divider(),
          const SizedBox(height: AppSpacing.xs),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _LegendDot(color: AppColors.primary, label: 'Available'),
              const SizedBox(width: AppSpacing.lg),
              _LegendDot(color: AppColors.textSecondary, label: 'Booked'),
              const SizedBox(width: AppSpacing.lg),
              _LegendDot(color: AppColors.warning, label: 'Request'),
            ],
          ),
        ],
      ),
    );
  }

  String _monthName(int m) {
    const names = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return names[m - 1];
  }
}

class _DayHeader extends StatelessWidget {
  final String text;

  const _DayHeader(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTypography.bodySmall.copyWith(
        color: AppColors.textSecondary,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _ScheduleItemCard extends StatelessWidget {
  final AvailabilityItem item;

  const _ScheduleItemCard({required this.item});

  void _confirmDelete(BuildContext context) {
    showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Availability Schedule?'),
        content: Text(
          'Are you sure you want to delete this ${item.availabilityType.replaceAll('_', ' ')} schedule (${item.availableFrom} to ${item.availableUntil})? This will deactivate it on the backend.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              context.read<AvailabilityBloc>().add(
                AvailabilityDeleteRequested(item.id),
              );
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddSlotDialog(BuildContext context) {
    final bloc = context.read<AvailabilityBloc>();
    showDialog<void>(
      context: context,
      builder: (ctx) => BlocProvider.value(
        value: bloc,
        child: _AddSlotDialog(
          availabilityId: item.id,
          defaultDate: item.availableFrom,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.date_range_rounded,
                  color: AppColors.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${item.availabilityType.replaceAll('_', ' ')}: ${item.availableFrom} to ${item.availableUntil}',
                      style: AppTypography.bodyMedium.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (item.minimumCompensation != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        'Min: ₹${item.minimumCompensation}',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.error,
                  size: 20,
                ),
                tooltip: 'Delete schedule',
                onPressed: () => _confirmDelete(context),
              ),
            ],
          ),
          if (item.slots.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            const Divider(height: 1),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Time Slots (${item.slots.length})',
              style: AppTypography.bodySmall.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: item.slots.map((slot) {
                return Chip(
                  labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                  padding: EdgeInsets.zero,
                  avatar: Icon(
                    slot.isBooked
                        ? Icons.lock_clock
                        : Icons.access_time_rounded,
                    size: 14,
                    color: slot.isBooked
                        ? AppColors.warning
                        : AppColors.primary,
                  ),
                  label: Text(
                    '${slot.slotDate} ${slot.startTime.length >= 5 ? slot.startTime.substring(0, 5) : slot.startTime} - ${slot.endTime.length >= 5 ? slot.endTime.substring(0, 5) : slot.endTime}',
                    style: TextStyle(
                      fontSize: 11,
                      color: slot.isBooked
                          ? AppColors.warning
                          : AppColors.textPrimary,
                    ),
                  ),
                  deleteIcon: const Icon(Icons.close_rounded, size: 14),
                  onDeleted: () {
                    context.read<AvailabilityBloc>().add(
                      AvailabilityDeleteSlotRequested(slot.id),
                    );
                  },
                );
              }).toList(),
            ),
          ],
          const SizedBox(height: AppSpacing.xs),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              icon: const Icon(Icons.more_time_rounded, size: 16),
              label: const Text('Add Slot', style: TextStyle(fontSize: 12)),
              onPressed: () => _showAddSlotDialog(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddSlotDialog extends StatefulWidget {
  final String availabilityId;
  final String defaultDate;

  const _AddSlotDialog({
    required this.availabilityId,
    required this.defaultDate,
  });

  @override
  State<_AddSlotDialog> createState() => _AddSlotDialogState();
}

class _AddSlotDialogState extends State<_AddSlotDialog> {
  late final TextEditingController _dateController;
  late final TextEditingController _startController;
  late final TextEditingController _endController;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _dateController = TextEditingController(text: widget.defaultDate);
    _startController = TextEditingController(text: '09:00:00');
    _endController = TextEditingController(text: '17:00:00');
  }

  @override
  void dispose() {
    _dateController.dispose();
    _startController.dispose();
    _endController.dispose();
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

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AvailabilityBloc>().add(
      AvailabilityCreateSlotRequested(
        availabilityId: widget.availabilityId,
        slotDate: _dateController.text.trim(),
        startTime: _normalizeTime(_startController.text),
        endTime: _normalizeTime(_endController.text),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Time Slot'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _dateController,
                decoration: const InputDecoration(
                  labelText: 'Slot Date (YYYY-MM-DD)',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: _startController,
                decoration: const InputDecoration(
                  labelText: 'Start Time (HH:MM:SS)',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: _endController,
                decoration: const InputDecoration(
                  labelText: 'End Time (HH:MM:SS)',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(onPressed: _submit, child: const Text('Add Slot')),
      ],
    );
  }
}

class _IncomingShiftRequestCard extends StatelessWidget {
  final ShiftRequestEntity request;

  const _IncomingShiftRequestCard({required this.request});

  void _respond(BuildContext context, bool accept) {
    showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          accept ? 'Accept Shift Request?' : 'Decline Shift Request?',
        ),
        content: Text(
          accept
              ? 'Accepting this request will inform ${request.hospitalName}.'
              : 'Are you sure you want to decline this shift request from ${request.hospitalName}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              context.read<AvailabilityBloc>().add(
                ShiftRequestRespondRequested(
                  requestId: request.id,
                  accept: accept,
                ),
              );
            },
            child: Text(
              accept ? 'Accept' : 'Decline',
              style: TextStyle(
                color: accept ? AppColors.primary : AppColors.error,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isPending = request.status.toUpperCase() == 'PENDING';
    final isAwaiting = request.isAwaitingConfirmation;
    final isConfirmed = request.isConfirmed;

    Color badgeColor;
    String badgeText;
    if (isConfirmed) {
      badgeColor = AppColors.success;
      badgeText = 'SHIFT CONFIRMED';
    } else if (isAwaiting) {
      badgeColor = AppColors.primary;
      badgeText = 'AWAITING HOSPITAL CONFIRMATION';
    } else if (isPending) {
      badgeColor = AppColors.warning;
      badgeText = 'PENDING YOUR RESPONSE';
    } else {
      badgeColor = AppColors.textSecondary;
      badgeText = request.status.replaceAll('_', ' ').toUpperCase();
    }

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  request.hospitalName,
                  style: AppTypography.titleMedium.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  badgeText,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: badgeColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Date: ${request.requirementDate} • ${request.startTime} - ${request.endTime}',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Compensation: ${request.compensation}',
            style: AppTypography.bodyMedium.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
          if (isPending) ...[
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _respond(context, false),
                    child: const Text('Decline'),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _respond(context, true),
                    child: const Text('Accept Shift'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _AvailabilityPreferencesSection extends StatefulWidget {
  final AvailabilityState state;

  const _AvailabilityPreferencesSection({required this.state});

  @override
  State<_AvailabilityPreferencesSection> createState() =>
      _AvailabilityPreferencesSectionState();
}

class _AvailabilityPreferencesSectionState
    extends State<_AvailabilityPreferencesSection> {
  final _radiusController = TextEditingController();
  final _minCompController = TextEditingController();
  bool _autoAccept = false;

  @override
  void initState() {
    super.initState();
    final pref = widget.state.preferences;
    if (pref != null) {
      _radiusController.text = pref.preferredRadiusKm?.toString() ?? '';
      _minCompController.text = pref.minimumCompensation ?? '';
      _autoAccept = pref.autoAccept;
    }
  }

  @override
  void didUpdateWidget(covariant _AvailabilityPreferencesSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state.preferences != widget.state.preferences) {
      final pref = widget.state.preferences;
      if (pref != null) {
        if (_radiusController.text !=
            (pref.preferredRadiusKm?.toString() ?? '')) {
          _radiusController.text = pref.preferredRadiusKm?.toString() ?? '';
        }
        if (_minCompController.text != (pref.minimumCompensation ?? '')) {
          _minCompController.text = pref.minimumCompensation ?? '';
        }
        setState(() {
          _autoAccept = pref.autoAccept;
        });
      }
    }
  }

  @override
  void dispose() {
    _radiusController.dispose();
    _minCompController.dispose();
    super.dispose();
  }

  void _savePreferences() {
    final radius = int.tryParse(_radiusController.text.trim());
    final comp = _minCompController.text.trim().isEmpty
        ? null
        : _minCompController.text.trim();

    context.read<AvailabilityBloc>().add(
      AvailabilityUpdatePreferencesRequested(
        preferredRadiusKm: radius,
        minimumCompensation: comp,
        autoAccept: _autoAccept,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Availability Preferences',
          style: AppTypography.titleMedium.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Configure your shift search radius and minimum expected compensation',
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AppTextField(
          controller: _radiusController,
          label: 'Preferred Radius (km)',
          hint: 'e.g. 25',
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppTextField(
          controller: _minCompController,
          label: 'Minimum Compensation per Shift (INR)',
          hint: 'e.g. 7500',
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: AppSpacing.md),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Auto-accept Verified Shifts'),
          subtitle: const Text(
            'Automatically accept shift requests matching your exact preferred criteria',
          ),
          value: _autoAccept,
          onChanged: (val) => setState(() => _autoAccept = val),
        ),
        const SizedBox(height: AppSpacing.md),
        PrimaryButton(label: 'Save Preferences', onPressed: _savePreferences),
      ],
    );
  }
}
