import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/dependency_injection.dart';
import '../../../../core/api/api_client.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/models/user_model.dart';
import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/components/app_bottom_sheet.dart';
import '../../../../design_system/components/app_empty_view.dart';
import '../../../../design_system/components/app_error_view.dart';
import '../../../../design_system/components/doctor_avatar.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../feed/data/datasources/feed_remote_data_source.dart';
import '../../../feed/data/repositories/feed_repository_impl.dart';
import '../../../feed/domain/entities/feed_category.dart';
import '../../../feed/domain/usecases/bookmark_usecases.dart';
import '../../../feed/domain/usecases/get_feed_posts_usecase.dart';
import '../../../feed/domain/usecases/post_management_usecases.dart';
import '../../../feed/presentation/bloc/feed_bloc.dart';
import '../../../feed/presentation/bloc/feed_event.dart';
import '../../../feed/presentation/bloc/feed_state.dart';
import '../../data/datasources/home_remote_data_source.dart';
import '../../data/repositories/home_repository_impl.dart';
import '../../domain/usecases/get_home_data_usecase.dart';
import '../../../professional_identity/presentation/bloc/doctor_profile_bloc.dart';
import '../bloc/home_bloc.dart';
import '../bloc/home_event.dart';
import 'edit_post_sheet.dart';
import 'feed_category_bar.dart';
import 'feed_post_card.dart';
import 'feed_skeleton_loader.dart';
import 'post_composer_sheet.dart';
import 'post_detail_sheet.dart';

/// Home tab: clean LinkedIn-style professional feed wall.
///
/// Features quick composer bar, category filter pills (All, Cases, Articles,
/// Media, Updates), skeleton loading state, persistent bookmarking, and
/// smooth infinite scroll. Strictly follows DocConnect Pro design tokens:
/// #0066FF primary, #F5F8FC background, #FFFFFF cards, #E4EAF2 borders, zero gradients.
class FeedTab extends StatelessWidget {
  const FeedTab({super.key});

  @override
  Widget build(BuildContext context) {
    final hasHomeBloc = context.readOrNull<HomeBloc>() != null;
    final currentUser = context.select<AuthBloc, UserModel?>((bloc) {
      final state = bloc.state;
      return state is AuthAuthenticated ? state.user : null;
    });

    final existingFeedBloc = context.readOrNull<FeedBloc>();
    final feedBlocProvider = existingFeedBloc != null
        ? const _FeedTabView()
        : BlocProvider(
            create: (context) {
              if (DependencyInjection.instance.isRegistered<FeedBloc>()) {
                return DependencyInjection.instance<FeedBloc>()
                  ..add(FeedStarted(userId: currentUser?.id));
              }
              final feedRepo = FeedRepositoryImpl(
                remoteDataSource: FeedRemoteDataSourceImpl(
                  apiClient: DependencyInjection.instance<ApiClient>(),
                ),
              );
              return FeedBloc(
                getFeedPosts: GetFeedPosts(feedRepo),
                createPost: CreatePost(feedRepo),
                likePost: LikePost(feedRepo),
                editPost: EditPost(feedRepo),
                deletePost: DeletePost(feedRepo),
                getBookmarkedPostIds: GetBookmarkedPostIds(feedRepo),
                toggleBookmarkPost: ToggleBookmarkPost(feedRepo),
              )..add(FeedStarted(userId: currentUser?.id));
            },
            child: const _FeedTabView(),
          );

    if (hasHomeBloc) {
      return feedBlocProvider;
    }

    return BlocProvider(
      create: (context) {
        if (DependencyInjection.instance.isRegistered<HomeBloc>()) {
          return DependencyInjection.instance<HomeBloc>()
            ..add(const HomeStarted());
        }
        return HomeBloc(
          getHomeData: GetHomeData(
            HomeRepositoryImpl(
              remoteDataSource: HomeRemoteDataSourceImpl(
                apiClient: DependencyInjection.instance<ApiClient>(),
              ),
            ),
          ),
        )..add(const HomeStarted());
      },
      child: feedBlocProvider,
    );
  }
}

class _FeedTabView extends StatefulWidget {
  const _FeedTabView();

  @override
  State<_FeedTabView> createState() => _FeedTabViewState();
}

class _FeedTabViewState extends State<_FeedTabView> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;
    if (maxScroll - currentScroll <= 300) {
      final feedBloc = context.read<FeedBloc>();
      if (feedBloc.state.hasMore &&
          feedBloc.state.status != FeedStatus.loadingMore &&
          feedBloc.state.status != FeedStatus.loading &&
          feedBloc.state.status != FeedStatus.refreshing) {
        feedBloc.add(const FeedLoadMoreRequested());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = context.select<AuthBloc, UserModel?>((bloc) {
      final state = bloc.state;
      return state is AuthAuthenticated ? state.user : null;
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: BlocConsumer<FeedBloc, FeedState>(
          listener: (context, state) {
            if (state.error != null) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text(state.error!.message),
                    backgroundColor: AppColors.error,
                  ),
                );
            }
          },
          builder: (context, feedState) {
            final displayPosts = feedState.filteredPosts;

            return RefreshIndicator(
              color: AppColors.primary,
              backgroundColor: Colors.white,
              onRefresh: () async {
                context.read<HomeBloc>().add(const HomeRefreshRequested());
                context.read<FeedBloc>().add(
                  FeedRefreshRequested(userId: currentUser?.id),
                );
              },
              child: CustomScrollView(
                controller: _scrollController,
                slivers: [
                  // ── Quick Post Composer Bar ──────────────────────────────
                  const SliverToBoxAdapter(child: _CompactPostComposerBar()),

                  // ── Feed Category Filter Pills ───────────────────────────
                  SliverToBoxAdapter(
                    child: FeedCategoryBar(
                      selectedCategory: feedState.selectedCategory,
                      onCategorySelected: (cat) {
                        context.read<FeedBloc>().add(FeedCategoryChanged(cat));
                      },
                    ),
                  ),

                  // ── Feed Content / Skeletons / Empty / Errors ────────────
                  if (feedState.status == FeedStatus.loading ||
                      feedState.status == FeedStatus.initial)
                    const SliverToBoxAdapter(
                      child: FeedSkeletonLoader(itemCount: 3),
                    )
                  else if (feedState.status == FeedStatus.failure &&
                      feedState.posts.isEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.xl,
                        ),
                        child: AppErrorView(
                          message:
                              feedState.error?.message ??
                              'Failed to load professional feed.',
                          onRetry: () {
                            context.read<HomeBloc>().add(
                              const HomeRefreshRequested(),
                            );
                            context.read<FeedBloc>().add(
                              FeedStarted(userId: currentUser?.id),
                            );
                          },
                          fullScreen: false,
                        ),
                      ),
                    )
                  else if (displayPosts.isEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.xxl,
                          horizontal: AppSpacing.md,
                        ),
                        child: feedState.posts.isEmpty
                            ? AppEmptyView(
                                title: 'No posts yet',
                                message:
                                    'Be the first doctor to share a clinical update, case study or research finding with your peers.',
                                icon: Icons.article_outlined,
                                fullScreen: false,
                                action: OutlinedButton.icon(
                                  onPressed: () {
                                    final feedBloc = context
                                        .readOrNull<FeedBloc>();
                                    final user = currentUser;
                                    showModalBottomSheet<void>(
                                      context: context,
                                      isScrollControlled: true,
                                      backgroundColor: Colors.transparent,
                                      builder: (modalContext) =>
                                          feedBloc != null
                                          ? BlocProvider<FeedBloc>.value(
                                              value: feedBloc,
                                              child: PostComposerSheet(
                                                feedBloc: feedBloc,
                                                onPostCreated: () {
                                                  feedBloc.add(
                                                    FeedRefreshRequested(
                                                      userId: user?.id,
                                                    ),
                                                  );
                                                },
                                              ),
                                            )
                                          : PostComposerSheet(
                                              onPostCreated: () {
                                                feedBloc?.add(
                                                  FeedRefreshRequested(
                                                    userId: user?.id,
                                                  ),
                                                );
                                              },
                                            ),
                                    );
                                  },
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(
                                      color: AppColors.primary,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                      vertical: 10,
                                    ),
                                  ),
                                  icon: const Icon(
                                    Icons.edit_outlined,
                                    size: 16,
                                    color: AppColors.primary,
                                  ),
                                  label: Text(
                                    'Create Post',
                                    style: AppTypography.labelLarge.copyWith(
                                      color: AppColors.primary,
                                      fontWeight: AppTypography.wSemiBold,
                                    ),
                                  ),
                                ),
                              )
                            : AppEmptyView(
                                title:
                                    'No ${feedState.selectedCategory.label} yet',
                                message:
                                    'There are no posts under this category right now. You can switch back to "All Posts" or share a new one.',
                                icon: Icons.filter_alt_off_outlined,
                                fullScreen: false,
                                action: OutlinedButton(
                                  onPressed: () => context.read<FeedBloc>().add(
                                    const FeedCategoryChanged(FeedCategory.all),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(
                                      color: AppColors.primary,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                      vertical: 10,
                                    ),
                                  ),
                                  child: Text(
                                    'Show All Posts',
                                    style: AppTypography.labelLarge.copyWith(
                                      color: AppColors.primary,
                                      fontWeight: AppTypography.wSemiBold,
                                    ),
                                  ),
                                ),
                              ),
                      ),
                    )
                  else ...[
                    // ── Scrollable Post Cards List ───────────────────────
                    SliverList(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        return FeedPostCard(
                          post: displayPosts[index],
                          currentUser: currentUser,
                          onLike: (postId) => context.read<FeedBloc>().add(
                            FeedPostLiked(postId),
                          ),
                          onBookmark: (postId) => context.read<FeedBloc>().add(
                            FeedPostBookmarkToggled(
                              postId,
                              userId: currentUser?.id,
                            ),
                          ),
                          onOpenComments: (post) async {
                            await AppBottomSheet.show(
                              context: context,
                              isScrollControlled: true,
                              wrapInScrollView: false,
                              showDragHandle: false,
                              blurBackdrop: true,
                              backgroundColor: Colors.transparent,
                              child: PostDetailSheet(
                                post: post,
                                currentUserId: currentUser?.id,
                              ),
                            );
                            if (context.mounted) {
                              context.read<FeedBloc>().add(
                                FeedRefreshRequested(userId: currentUser?.id),
                              );
                            }
                          },
                          onEdit: (post) {
                            AppBottomSheet.show(
                              context: context,
                              isScrollControlled: true,
                              wrapInScrollView: false,
                              showDragHandle: false,
                              backgroundColor: Colors.transparent,
                              child: EditPostSheet(post: post),
                            );
                          },
                          onDelete: (postId) {
                            context.read<FeedBloc>().add(
                              FeedPostDeleted(postId: postId),
                            );
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                const SnackBar(
                                  content: Text('Post deleted'),
                                  duration: Duration(seconds: 2),
                                ),
                              );
                          },
                        );
                      }, childCount: displayPosts.length),
                    ),
                    if (feedState.status == FeedStatus.loadingMore)
                      const SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.all(AppSpacing.md),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                    if (feedState.hasMore &&
                        feedState.status != FeedStatus.loadingMore)
                      SliverToBoxAdapter(
                        child: _LoadMoreButton(
                          onPressed: () => context.read<FeedBloc>().add(
                            const FeedLoadMoreRequested(),
                          ),
                        ),
                      ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _LoadMoreButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _LoadMoreButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Center(
        child: OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: AppColors.primary),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          child: Text(
            'Load more posts',
            style: AppTypography.labelLarge.copyWith(
              color: AppColors.primary,
              fontWeight: AppTypography.wSemiBold,
            ),
          ),
        ),
      ),
    );
  }
}

class _CompactPostComposerBar extends StatelessWidget {
  const _CompactPostComposerBar();

  @override
  Widget build(BuildContext context) {
    final user = context.select<AuthBloc, UserModel?>((bloc) {
      final state = bloc.state;
      return state is AuthAuthenticated ? state.user : null;
    });
    final profilePhoto = context
        .watch<DoctorProfileBloc?>()
        ?.state
        .profile
        ?.photoFileId;
    final firstName = user?.firstName ?? 'Doctor';
    final lastName = user?.lastName;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border, width: 0.8)),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          DoctorAvatar(
            photoUrl: profilePhoto ?? user?.profileImage,
            firstName: firstName,
            lastName: lastName,
            size: 40,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: InkWell(
              onTap: () {
                final feedBloc = context.readOrNull<FeedBloc>();
                showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (modalContext) => feedBloc != null
                      ? BlocProvider<FeedBloc>.value(
                          value: feedBloc,
                          child: PostComposerSheet(
                            feedBloc: feedBloc,
                            onPostCreated: () {
                              feedBloc.add(
                                FeedRefreshRequested(userId: user?.id),
                              );
                            },
                          ),
                        )
                      : PostComposerSheet(
                          onPostCreated: () {
                            feedBloc?.add(
                              FeedRefreshRequested(userId: user?.id),
                            );
                          },
                        ),
                );
              },
              borderRadius: BorderRadius.circular(24),
              child: Container(
                height: 40,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                alignment: Alignment.centerLeft,
                decoration: BoxDecoration(
                  color: AppColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.border, width: 0.8),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Share a clinical insight, case or update...',
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const Icon(
                      Icons.image_outlined,
                      size: 20,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
