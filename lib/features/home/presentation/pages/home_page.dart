import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/app_router.dart';
import '../../../../app/dependency_injection.dart';
import '../../../../core/api/api_client.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/models/user_model.dart';
import '../../../../core/enums/user_role.dart';
import '../../../../core/storage/session_service.dart';
import '../../../hospital/presentation/bloc/hospital_bloc.dart';
import '../../../professional_identity/presentation/bloc/doctor_profile_bloc.dart';
import '../../../professional_identity/presentation/bloc/doctor_profile_event.dart';
import '../../../../design_system/colors/app_colors.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../feed/domain/usecases/bookmark_usecases.dart';
import '../../../feed/domain/usecases/get_feed_posts_usecase.dart';
import '../../../feed/domain/usecases/post_management_usecases.dart';
import '../../../feed/presentation/bloc/feed_bloc.dart';
import '../../../feed/presentation/bloc/feed_event.dart';
import '../../data/datasources/home_remote_data_source.dart';
import '../../data/repositories/home_repository_impl.dart';
import '../../domain/usecases/get_home_data_usecase.dart';
import '../bloc/home_bloc.dart';
import '../bloc/home_event.dart';
import '../bloc/home_state.dart';
import '../widgets/account_tab.dart';
import '../widgets/doc_connect_header.dart';
import '../widgets/feed_tab.dart';
import '../widgets/jobs_tab.dart';
import '../widgets/main_navigation_bar.dart';
import '../widgets/network_tab.dart';
import '../widgets/post_composer_sheet.dart';

/// Main application shell after sign-in.
///
/// Hosts the four primary destinations (Home feed, Network, Jobs, Profile) in an
/// [IndexedStack] and drives navigation through the custom DocConnect Pro
/// floating navigation bar in [MainNavigationBar].
///
/// Scopes a single [HomeBloc] across all tabs to eliminate redundant dashboard
/// requests and ensure synchronized data across Feed, Network and Jobs tabs.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  MainTab _selected = MainTab.home;
  late final HomeBloc _homeBloc;
  late final FeedBloc _feedBloc;
  DoctorProfileBloc? _profileBloc;
  HospitalBloc? _hospitalBloc;

  @override
  void initState() {
    super.initState();
    if (DependencyInjection.instance.isRegistered<HospitalBloc>()) {
      _hospitalBloc = DependencyInjection.instance<HospitalBloc>();
    }
    if (DependencyInjection.instance.isRegistered<DoctorProfileBloc>()) {
      _profileBloc = DependencyInjection.instance<DoctorProfileBloc>();
    }

    if (DependencyInjection.instance.isRegistered<SessionService>()) {
      DependencyInjection.instance<SessionService>().getUserRole().then((role) {
        if (!mounted) return;
        if (role?.isHospital == true) {
          _hospitalBloc?.add(const HospitalDashboardLoadRequested());
        } else {
          _profileBloc?.add(const DoctorProfileLoadRequested());
        }
      });
    } else {
      _profileBloc?.add(const DoctorProfileLoadRequested());
    }
    _homeBloc = DependencyInjection.instance.isRegistered<HomeBloc>()
        ? DependencyInjection.instance<HomeBloc>()
        : HomeBloc(
            getHomeData:
                DependencyInjection.instance.isRegistered<GetHomeData>()
                ? DependencyInjection.instance<GetHomeData>()
                : GetHomeData(
                    HomeRepositoryImpl(
                      remoteDataSource: HomeRemoteDataSourceImpl(
                        apiClient: DependencyInjection.instance<ApiClient>(),
                      ),
                    ),
                  ),
          );
    _homeBloc.add(const HomeStarted());

    _feedBloc = DependencyInjection.instance.isRegistered<FeedBloc>()
        ? DependencyInjection.instance<FeedBloc>()
        : FeedBloc(
            getFeedPosts: DependencyInjection.instance<GetFeedPosts>(),
            createPost: DependencyInjection.instance<CreatePost>(),
            likePost: DependencyInjection.instance<LikePost>(),
            editPost: DependencyInjection.instance<EditPost>(),
            deletePost: DependencyInjection.instance<DeletePost>(),
            getBookmarkedPostIds:
                DependencyInjection.instance
                    .isRegistered<GetBookmarkedPostIds>()
                ? DependencyInjection.instance<GetBookmarkedPostIds>()
                : null,
            toggleBookmarkPost:
                DependencyInjection.instance.isRegistered<ToggleBookmarkPost>()
                ? DependencyInjection.instance<ToggleBookmarkPost>()
                : null,
          );
    final authState = context.readOrNull<AuthBloc>()?.state;
    final currentUserId =
        authState is AuthAuthenticated ? authState.user?.id : null;
    _feedBloc.add(FeedStarted(userId: currentUserId));
  }

  @override
  void dispose() {
    _homeBloc.close();
    _feedBloc.close();
    _profileBloc?.close();
    _hospitalBloc?.close();
    super.dispose();
  }

  void _openComposer() {
    final user = context.readOrNull<AuthBloc>()?.state is AuthAuthenticated
        ? (context.readOrNull<AuthBloc>()!.state as AuthAuthenticated).user
        : null;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalContext) => BlocProvider<FeedBloc>.value(
        value: _feedBloc,
        child: PostComposerSheet(
          feedBloc: _feedBloc,
          onPostCreated: () {
            _feedBloc.add(FeedRefreshRequested(userId: user?.id));
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = context.select<AuthBloc, UserModel?>((bloc) {
      final state = bloc.state;
      return state is AuthAuthenticated ? state.user : null;
    });

    return MultiBlocProvider(
      providers: [
        BlocProvider<HomeBloc>.value(value: _homeBloc),
        BlocProvider<FeedBloc>.value(value: _feedBloc),
        if (_profileBloc != null)
          BlocProvider<DoctorProfileBloc>.value(value: _profileBloc!),
        if (_hospitalBloc != null)
          BlocProvider<HospitalBloc>.value(value: _hospitalBloc!),
      ],
      child: BlocBuilder<HomeBloc, HomeState>(
        builder: (context, homeState) {
          final unreadNotifications = homeState.data?.unreadNotifications ?? 0;
          final unreadMessages = homeState.data?.unreadMessages ?? 0;

          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: _selected == MainTab.home
                ? DocConnectHeader(
                    currentUser: currentUser,
                    unreadNotifications: unreadNotifications,
                    unreadMessages: unreadMessages,
                    onNotificationsTap: () async {
                      await context.push(AppRouter.notificationsRoute);
                      if (!mounted) return;
                      _homeBloc.add(const HomeRefreshRequested());
                    },
                    onMessagesTap: () async {
                      await context.push(AppRouter.messagesRoute);
                      if (!mounted) return;
                      _homeBloc.add(const HomeRefreshRequested());
                    },
                  )
                : null,
            body: IndexedStack(
              index: _selected.index,
              children: const [
                FeedTab(),
                NetworkTab(),
                JobsTab(),
                AccountTab(),
              ],
            ),
            bottomNavigationBar: MainNavigationBar(
              selected: _selected,
              onTabSelected: (tab) => setState(() => _selected = tab),
              onPostPressed: _openComposer,
            ),
          );
        },
      ),
    );
  }
}
