import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/app_router.dart';
import '../../../../app/dependency_injection.dart';
import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import '../../domain/entities/app_notification.dart';
import '../bloc/notifications_bloc.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    try {
      context.read<NotificationsBloc>();
      return const _NotificationsView();
    } catch (_) {
      if (!DependencyInjection.instance.isRegistered<NotificationsBloc>()) {
        return const _NotificationsView();
      }
      return BlocProvider<NotificationsBloc>.value(
        value: DependencyInjection.instance<NotificationsBloc>()
          ..add(const NotificationsLoadRequested(refresh: true)),
        child: const _NotificationsView(),
      );
    }
  }
}

class _NotificationsView extends StatefulWidget {
  const _NotificationsView();

  @override
  State<_NotificationsView> createState() => _NotificationsViewState();
}

class _NotificationsViewState extends State<_NotificationsView> {
  int _selectedCategoryIndex = 0; // 0: All, 1: Jobs, 2: Network, 3: Shifts

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Notifications',
              style: AppTypography.titleMedium.copyWith(
                fontWeight: AppTypography.wBold,
                color: AppColors.textPrimary,
              ),
            ),
            BlocBuilder<NotificationsBloc, NotificationsState>(
              builder: (context, state) {
                if (state.unreadCount > 0) {
                  return Container(
                    margin: const EdgeInsets.only(left: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0066FF),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${state.unreadCount}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ],
        ),
        backgroundColor: AppColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1.0),
          child: Divider(height: 1, color: AppColors.border),
        ),
        actions: [
          BlocBuilder<NotificationsBloc, NotificationsState>(
            builder: (context, state) {
              return Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: AppSpacing.sm,
                ),
                child: OutlinedButton(
                  onPressed: state.unreadCount > 0
                      ? () {
                          context.read<NotificationsBloc>().add(
                            const MarkAllNotificationsReadRequested(),
                          );
                        }
                      : null,
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(
                      color: state.unreadCount > 0
                          ? const Color(0xFF0066FF)
                          : AppColors.border,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 0,
                    ),
                  ),
                  child: Text(
                    'Mark all read',
                    style: TextStyle(
                      color: state.unreadCount > 0
                          ? const Color(0xFF0066FF)
                          : AppColors.textTertiary,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Tabs (All / Jobs / Network / Shifts)
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip(
                    label: 'All',
                    isSelected: _selectedCategoryIndex == 0,
                    onTap: () => setState(() => _selectedCategoryIndex = 0),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  _buildFilterChip(
                    label: 'Jobs',
                    isSelected: _selectedCategoryIndex == 1,
                    onTap: () => setState(() => _selectedCategoryIndex = 1),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  _buildFilterChip(
                    label: 'Network',
                    isSelected: _selectedCategoryIndex == 2,
                    onTap: () => setState(() => _selectedCategoryIndex = 2),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  _buildFilterChip(
                    label: 'Shifts',
                    isSelected: _selectedCategoryIndex == 3,
                    onTap: () => setState(() => _selectedCategoryIndex = 3),
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1, color: AppColors.border),

          // Notifications List
          Expanded(
            child: BlocBuilder<NotificationsBloc, NotificationsState>(
              builder: (context, state) {
                if (state.status == NotificationsStatus.loading &&
                    state.notifications.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state.status == NotificationsStatus.failure &&
                    state.notifications.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.error_outline_rounded,
                            size: 48,
                            color: AppColors.error,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            'Failed to load notifications',
                            style: AppTypography.titleSmall.copyWith(
                              fontWeight: AppTypography.wSemiBold,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            state.errorMessage ??
                                'Please check your connection and try again.',
                            textAlign: TextAlign.center,
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          ElevatedButton(
                            onPressed: () {
                              context.read<NotificationsBloc>().add(
                                const NotificationsLoadRequested(refresh: true),
                              );
                            },
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final displayList = state.notifications.where((n) {
                  if (_selectedCategoryIndex == 1) {
                    final t = n.type.toUpperCase();
                    return t.contains('JOB') || t.contains('APPLICATION');
                  } else if (_selectedCategoryIndex == 2) {
                    final t = n.type.toUpperCase();
                    return t.contains('CONNECTION') || t.contains('NETWORK');
                  } else if (_selectedCategoryIndex == 3) {
                    final t = n.type.toUpperCase();
                    return t.contains('SHIFT') || t.contains('AVAILABILITY');
                  }
                  return true;
                }).toList();

                if (displayList.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              shape: BoxShape.circle,
                              border: Border.all(color: AppColors.border),
                            ),
                            child: const Icon(
                              Icons.notifications_none_rounded,
                              size: 36,
                              color: AppColors.textTertiary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            _selectedCategoryIndex == 0
                                ? 'No notifications yet'
                                : 'No notifications in this category',
                            style: AppTypography.titleMedium.copyWith(
                              fontWeight: AppTypography.wSemiBold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            _selectedCategoryIndex == 0
                                ? 'We will notify you about connection requests, job alerts, shifts and messages.'
                                : 'Check back later for updates.',
                            textAlign: TextAlign.center,
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    context.read<NotificationsBloc>().add(
                      const NotificationsLoadRequested(
                        refresh: true,
                      ),
                    );
                  },
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.xs,
                    ),
                    itemCount: displayList.length,
                    separatorBuilder: (context, index) => const Divider(
                      height: 1,
                      indent: 64,
                      color: AppColors.border,
                    ),
                    itemBuilder: (context, index) {
                      final item = displayList[index];
                      return _NotificationTile(
                        notification: item,
                        onTap: () => _handleNotificationTap(context, item),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: AppTypography.labelMedium.copyWith(
            color: isSelected ? Colors.white : AppColors.textSecondary,
            fontWeight: isSelected
                ? AppTypography.wBold
                : AppTypography.wMedium,
          ),
        ),
      ),
    );
  }

  void _handleNotificationTap(BuildContext context, AppNotification item) {
    if (!item.isRead) {
      context.read<NotificationsBloc>().add(
        NotificationMarkReadRequested(item.id),
      );
    }

    // Deep link or type-based navigation
    if (item.deepLink != null && item.deepLink!.isNotEmpty) {
      try {
        context.push(item.deepLink!);
        return;
      } catch (_) {}
    }

    switch (item.type.toUpperCase()) {
      case 'CONNECTION_REQUEST':
        context.push(AppRouter.doctorNetworkRoute);
        break;
      case 'APPLICATION_STATUS_CHANGED':
      case 'JOB_ALERT':
        context.push(AppRouter.jobsRoute);
        break;
      case 'SHIFT_REQUEST':
        context.push(AppRouter.availabilityRoute);
        break;
      case 'NEW_MESSAGE':
        context.push(AppRouter.messagesRoute);
        break;
      case 'VERIFICATION_APPROVED':
      case 'VERIFICATION_REJECTED':
        context.push(AppRouter.profileRoute);
        break;
      default:
        break;
    }
  }
}

class _NotificationTile extends StatelessWidget {
  final AppNotification notification;
  final VoidCallback onTap;

  const _NotificationTile({required this.notification, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isUnread = !notification.isRead;

    return Material(
      color: isUnread ? const Color(0xFFF2F7FF) : AppColors.surface,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon by type
              _buildTypeIcon(notification.type),
              const SizedBox(width: AppSpacing.sm),

              // Title, body and time
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            style: AppTypography.titleSmall.copyWith(
                              fontWeight: isUnread
                                  ? AppTypography.wBold
                                  : AppTypography.wSemiBold,
                              color: AppColors.textPrimary,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        if (notification.createdAt != null)
                          Text(
                            _formatRelativeTime(notification.createdAt!),
                            style: AppTypography.labelSmall.copyWith(
                              color: AppColors.textTertiary,
                              fontSize: 11,
                            ),
                          ),
                      ],
                    ),
                    if (notification.body != null &&
                        notification.body!.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        notification.body!,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // Blue unread indicator dot
              if (isUnread) ...[
                const SizedBox(width: AppSpacing.xs),
                Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.only(top: 6),
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTypeIcon(String type) {
    IconData iconData;
    Color iconColor;
    Color bgColor;

    switch (type.toUpperCase()) {
      case 'CONNECTION_REQUEST':
      case 'CONNECTION_ACCEPTED':
        iconData = Icons.people_alt_rounded;
        iconColor = const Color(0xFF0066FF);
        bgColor = const Color(0xFFE8F1FF);
        break;
      case 'APPLICATION_STATUS_CHANGED':
      case 'JOB_ALERT':
        iconData = Icons.work_outline_rounded;
        iconColor = const Color(0xFF00897B);
        bgColor = const Color(0xFFE0F2F1);
        break;
      case 'SHIFT_REQUEST':
      case 'SHIFT_ACCEPTED':
      case 'SHIFT_CONFIRMED':
        iconData = Icons.local_hospital_rounded;
        iconColor = const Color(0xFFE53935);
        bgColor = const Color(0xFFFFEBEE);
        break;
      case 'NEW_MESSAGE':
        iconData = Icons.chat_bubble_outline_rounded;
        iconColor = const Color(0xFF0066FF);
        bgColor = const Color(0xFFE8F1FF);
        break;
      case 'VERIFICATION_APPROVED':
        iconData = Icons.verified_outlined;
        iconColor = const Color(0xFF2E7D32);
        bgColor = const Color(0xFFE8F5E9);
        break;
      case 'VERIFICATION_REJECTED':
        iconData = Icons.error_outline_rounded;
        iconColor = const Color(0xFFD32F2F);
        bgColor = const Color(0xFFFFEBEE);
        break;
      default:
        iconData = Icons.notifications_none_rounded;
        iconColor = AppColors.textSecondary;
        bgColor = const Color(0xFFF0F2F5);
        break;
    }

    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
      child: Icon(iconData, color: iconColor, size: 20),
    );
  }

  String _formatRelativeTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inSeconds < 60) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    }
  }
}
