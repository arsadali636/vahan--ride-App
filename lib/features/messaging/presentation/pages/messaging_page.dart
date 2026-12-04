import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/dependency_injection.dart';
import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import '../../domain/entities/conversation.dart';
import '../bloc/messaging_bloc.dart';
import '../dialogs/new_conversation_dialog.dart';
import 'chat_page.dart';

class MessagingPage extends StatelessWidget {
  const MessagingPage({super.key});

  @override
  Widget build(BuildContext context) {
    try {
      context.read<MessagingBloc>();
      return const _MessagingView();
    } catch (_) {
      if (!DependencyInjection.instance.isRegistered<MessagingBloc>()) {
        return const _MessagingView();
      }
      return BlocProvider<MessagingBloc>.value(
        value: DependencyInjection.instance<MessagingBloc>()
          ..add(const ConversationsLoadRequested(refresh: true)),
        child: const _MessagingView(),
      );
    }
  }
}

class _MessagingView extends StatefulWidget {
  const _MessagingView();

  @override
  State<_MessagingView> createState() => _MessagingViewState();
}

class _MessagingViewState extends State<_MessagingView> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim().toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<MessagingBloc, MessagingState>(
      listenWhen: (previous, current) =>
          current.startedConversation != null &&
          current.startedConversation != previous.startedConversation,
      listener: (context, state) {
        if (state.startedConversation != null) {
          final conv = state.startedConversation!;
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (ctx) => BlocProvider<MessagingBloc>.value(
                value: context.read<MessagingBloc>(),
                child: ChatPage(conversation: conv),
              ),
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(
            'Messaging',
            style: AppTypography.titleMedium.copyWith(
              fontWeight: AppTypography.wBold,
              color: AppColors.textPrimary,
            ),
          ),
          backgroundColor: AppColors.surface,
          elevation: 0,
          scrolledUnderElevation: 0,
          actions: [
            // ✏️ New Button
            Padding(
              padding: const EdgeInsets.symmetric(
                vertical: AppSpacing.xs,
                horizontal: AppSpacing.sm,
              ),
              child: OutlinedButton.icon(
                icon: const Text('✏️', style: TextStyle(fontSize: 12)),
                label: Text(
                  'New',
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.primary,
                    fontWeight: AppTypography.wBold,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 0,
                  ),
                  side: const BorderSide(color: AppColors.primary),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: () => NewConversationDialog.show(context),
              ),
            ),
          ],
          bottom: const PreferredSize(
            preferredSize: Size.fromHeight(1.0),
            child: Divider(height: 1, color: AppColors.border),
          ),
        ),
        body: Column(
          children: [
            // Search Input
            Container(
              color: AppColors.surface,
              padding: const EdgeInsets.all(AppSpacing.md),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search messages...',
                  hintStyle: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textTertiary,
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppColors.textTertiary,
                    size: 20,
                  ),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: const BorderSide(
                      color: AppColors.primary,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ),
            const Divider(height: 1, color: AppColors.border),

            // Conversations List
            Expanded(
              child: BlocBuilder<MessagingBloc, MessagingState>(
                builder: (context, state) {
                  if (state.conversationsStatus == MessagingStatus.loading &&
                      state.conversations.isEmpty) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (state.conversationsStatus == MessagingStatus.failure &&
                      state.conversations.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.chat_bubble_outline_rounded,
                              size: 48,
                              color: AppColors.error,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              'Failed to load conversations',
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
                                context.read<MessagingBloc>().add(
                                  const ConversationsLoadRequested(
                                    refresh: true,
                                  ),
                                );
                              },
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  final filtered = state.conversations.where((c) {
                    if (_searchQuery.isEmpty) return true;
                    final name = (c.participantName ?? '').toLowerCase();
                    final msg = (c.lastMessage ?? '').toLowerCase();
                    return name.contains(_searchQuery) ||
                        msg.contains(_searchQuery);
                  }).toList();

                  if (filtered.isEmpty) {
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
                                Icons.chat_bubble_outline_rounded,
                                size: 36,
                                color: AppColors.textTertiary,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              _searchQuery.isNotEmpty
                                  ? 'No messages match "$_searchQuery"'
                                  : 'No messages yet',
                              style: AppTypography.titleMedium.copyWith(
                                fontWeight: AppTypography.wSemiBold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xxs),
                            Text(
                              _searchQuery.isNotEmpty
                                  ? 'Try searching with another doctor name or keyword.'
                                  : 'Tap "New" to start a direct message with a doctor.',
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
                      context.read<MessagingBloc>().add(
                        const ConversationsLoadRequested(refresh: true),
                      );
                    },
                    child: ListView.separated(
                      itemCount: filtered.length,
                      separatorBuilder: (context, index) => const Divider(
                        height: 1,
                        indent: 76,
                        color: AppColors.border,
                      ),
                      itemBuilder: (context, index) {
                        final conv = filtered[index];
                        return _ConversationTile(
                          conversation: conv,
                          onTap: () {
                            context.read<MessagingBloc>().add(
                              ConversationSelected(conv),
                            );
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (ctx) =>
                                    BlocProvider<MessagingBloc>.value(
                                      value: context.read<MessagingBloc>(),
                                      child: ChatPage(conversation: conv),
                                    ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConversationTile extends StatelessWidget {
  final Conversation conversation;
  final VoidCallback onTap;

  const _ConversationTile({required this.conversation, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isUnread = conversation.isUnread;
    final participantName = conversation.participantName ?? 'Colleague Doctor';

    return Material(
      color: isUnread ? const Color(0xFFF2F7FF) : AppColors.surface,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: 12,
          ),
          child: Row(
            children: [
              // Initials Avatar
              CircleAvatar(
                radius: 24,
                backgroundColor: conversation.avatarColor,
                child: Text(
                  conversation.initials,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),

              // Participant Name & Last Message
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            participantName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.titleSmall.copyWith(
                              fontWeight: isUnread
                                  ? AppTypography.wBold
                                  : AppTypography.wSemiBold,
                              color: AppColors.textPrimary,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        if (conversation.lastMessageAt != null)
                          Text(
                            _formatTime(conversation.lastMessageAt!),
                            style: AppTypography.labelSmall.copyWith(
                              color: isUnread
                                  ? AppColors.primary
                                  : AppColors.textTertiary,
                              fontWeight: isUnread
                                  ? AppTypography.wSemiBold
                                  : AppTypography.wRegular,
                              fontSize: 11,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      conversation.lastMessage ?? 'No messages yet',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySmall.copyWith(
                        color: isUnread
                            ? AppColors.textPrimary
                            : AppColors.textSecondary,
                        fontWeight: isUnread
                            ? AppTypography.wMedium
                            : AppTypography.wRegular,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),

              // Blue Unread Dot
              if (isUnread) ...[
                const SizedBox(width: AppSpacing.xs),
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Color(0xFF0A66C2),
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

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays == 0) {
      final hour = dateTime.hour.toString().padLeft(2, '0');
      final minute = dateTime.minute.toString().padLeft(2, '0');
      return '$hour:$minute';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${dateTime.day}/${dateTime.month}';
    }
  }
}
