import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/app_router.dart';
import '../../../../app/dependency_injection.dart';
import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/components/app_empty_view.dart';
import '../../../../design_system/components/app_error_view.dart';
import '../../../../design_system/components/app_loader.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import '../../domain/entities/doctor_search_result.dart';
import '../bloc/doctor_network_bloc.dart';
import '../bloc/doctor_network_event.dart';
import '../bloc/doctor_network_state.dart';
import '../widgets/doctor_search_bar.dart';
import '../widgets/doctor_search_filters.dart';
import '../widgets/doctor_search_result_card.dart';

/// Doctor discovery and network directory screen matching the Web Application.
class DoctorSearchPage extends StatefulWidget {
  final DoctorNetworkBloc? bloc;

  const DoctorSearchPage({super.key, this.bloc});

  @override
  State<DoctorSearchPage> createState() => _DoctorSearchPageState();
}

class _DoctorSearchPageState extends State<DoctorSearchPage>
    with SingleTickerProviderStateMixin {
  final TextEditingController _queryController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _scrollController.addListener(_maybeLoadMore);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _queryController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _maybeLoadMore() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 240) {
      context.read<DoctorNetworkBloc>().add(
        const DoctorSearchLoadMoreRequested(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.bloc != null) {
      return BlocProvider<DoctorNetworkBloc>.value(
        value: widget.bloc!,
        child: _buildScaffold(context),
      );
    }

    if (!DependencyInjection.isRegistered<DoctorNetworkBloc>()) {
      return const Scaffold(body: Center(child: Text('My Network')));
    }

    return BlocProvider<DoctorNetworkBloc>(
      create: (_) {
        final bloc = DependencyInjection.get<DoctorNetworkBloc>();
        bloc.add(const DoctorSearchStarted());
        bloc.add(const DoctorConnectionsLoadRequested(type: 'accepted'));
        return bloc;
      },
      child: _buildScaffold(context),
    );
  }

  Widget _buildScaffold(BuildContext context) {
    return Builder(
      builder: (context) {
        final bloc = context.read<DoctorNetworkBloc>();

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: Text(
              'Find doctors',
              style: AppTypography.titleLarge.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            backgroundColor: Colors.white,
            elevation: 0,
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(48),
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(bottom: BorderSide(color: AppColors.border)),
                ),
                child: TabBar(
                  controller: _tabController,
                  indicatorColor: AppColors.primary,
                  indicatorWeight: 3,
                  labelColor: AppColors.primary,
                  unselectedLabelColor: AppColors.textSecondary,
                  labelStyle: AppTypography.labelMedium.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  tabs: const [
                    Tab(text: 'Verified Doctors'),
                    Tab(text: 'My Connections'),
                  ],
                ),
              ),
            ),
          ),
          body: BlocListener<DoctorNetworkBloc, DoctorNetworkState>(
            listener: (context, state) {
              if (state.actionMessage != null) {
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: Text(state.actionMessage!),
                      behavior: SnackBarBehavior.floating,
                      duration: const Duration(seconds: 2),
                    ),
                  );
              }
            },
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildDoctorsTab(context, bloc),
                _buildConnectionsTab(context, bloc),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDoctorsTab(BuildContext context, DoctorNetworkBloc bloc) {
    return Column(
      children: [
        Container(
          color: Colors.white,
          padding: const EdgeInsets.only(bottom: AppSpacing.xs),
          child: Column(
            children: [
              DoctorSearchBar(
                controller: _queryController,
                onChanged: (value) => bloc.add(DoctorSearchQueryChanged(value)),
              ),
              DoctorSearchFilterBar(
                filters: context.select(
                  (DoctorNetworkBloc b) => b.state.filters,
                ),
                onResult: (result) {
                  if (result.clearedAll) {
                    _queryController.clear();
                    bloc.add(const DoctorSearchCleared());
                  } else {
                    bloc.add(DoctorSearchFiltersChanged(result.filters));
                  }
                },
              ),
            ],
          ),
        ),
        BlocBuilder<DoctorNetworkBloc, DoctorNetworkState>(
          buildWhen: (prev, curr) => prev.total != curr.total,
          builder: (context, state) {
            if (state.status == DoctorNetworkStatus.loaded ||
                state.status == DoctorNetworkStatus.loadingMore) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                color: AppColors.background,
                child: Text(
                  '${state.total} results',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              );
            }
            return const SizedBox.shrink();
          },
        ),
        Expanded(
          child: BlocBuilder<DoctorNetworkBloc, DoctorNetworkState>(
            builder: (context, state) {
              return _SearchBody(
                state: state,
                scrollController: _scrollController,
                onConnect: (doctor) =>
                    bloc.add(DoctorConnectionRequested(doctor.id)),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildConnectionsTab(BuildContext context, DoctorNetworkBloc bloc) {
    return BlocBuilder<DoctorNetworkBloc, DoctorNetworkState>(
      builder: (context, state) {
        if (state.isLoadingConnections) {
          return const Center(child: AppLoader(label: 'Loading connections…'));
        }

        if (state.connections.isEmpty) {
          return const AppEmptyView(
            title: 'No Connections Yet',
            message:
                'Connect with colleagues from the Verified Doctors tab to build your healthcare network.',
            icon: Icons.people_outline_rounded,
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            bloc.add(const DoctorConnectionsLoadRequested(type: 'accepted'));
          },
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            itemCount: state.connections.length,
            itemBuilder: (context, index) {
              final conn = state.connections[index];
              return Card(
                margin: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: 4,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: AppColors.border),
                ),
                elevation: 0,
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: AppColors.primary,
                    child: Icon(Icons.person, color: Colors.white),
                  ),
                  title: Text(
                    'Connection ID: ${conn.id.substring(0, 8)}...',
                    style: AppTypography.bodyMedium.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    'Status: ${conn.status} · ${conn.createdAt.split('T').first}',
                    style: AppTypography.caption,
                  ),
                  trailing: conn.isAccepted
                      ? const Chip(
                          label: Text('Connected'),
                          backgroundColor: Color(0xFFE8F5E9),
                          labelStyle: TextStyle(
                            color: Color(0xFF2E7D32),
                            fontSize: 12,
                          ),
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(
                                Icons.check_circle_outline,
                                color: AppColors.success,
                              ),
                              tooltip: 'Accept',
                              onPressed: () => bloc.add(
                                DoctorConnectionAcceptRequested(conn.id),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.cancel_outlined,
                                color: AppColors.error,
                              ),
                              tooltip: 'Decline',
                              onPressed: () => bloc.add(
                                DoctorConnectionRejectRequested(conn.id),
                              ),
                            ),
                          ],
                        ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _SearchBody extends StatelessWidget {
  final DoctorNetworkState state;
  final ScrollController scrollController;
  final ValueChanged<DoctorSearchResult> onConnect;

  const _SearchBody({
    required this.state,
    required this.scrollController,
    required this.onConnect,
  });

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<DoctorNetworkBloc>();

    switch (state.status) {
      case DoctorNetworkStatus.initial:
        return const AppEmptyView(
          title: 'Discover doctors',
          message:
              'Search by name, specialty or location to build your '
              'professional network.',
          icon: Icons.people_alt_outlined,
        );
      case DoctorNetworkStatus.loading:
        return const AppLoader(label: 'Finding verified doctors…');
      case DoctorNetworkStatus.failure:
        return AppErrorView(
          title: 'Could not search doctors',
          message: state.error?.message,
          onRetry: () => bloc.add(const DoctorSearchStarted()),
        );
      case DoctorNetworkStatus.empty:
        return const AppEmptyView(
          title: 'No doctors found',
          message: 'Try changing your search or filters.',
          icon: Icons.search_off_rounded,
        );
      case DoctorNetworkStatus.loaded:
      case DoctorNetworkStatus.loadingMore:
      case DoctorNetworkStatus.refreshing:
        return RefreshIndicator(
          onRefresh: () async {
            bloc.add(const DoctorSearchRefreshRequested());
          },
          child: ListView.builder(
            controller: scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            itemCount: state.results.length + (state.isLoadingMore ? 1 : 0),
            itemBuilder: (context, index) {
              if (index >= state.results.length) {
                return const Padding(
                  padding: EdgeInsets.all(AppSpacing.lg),
                  child: Center(
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    ),
                  ),
                );
              }
              final result = state.results[index];
              final connStatus = state.connectionStatuses[result.id] ?? 'NONE';

              return DoctorSearchResultCard(
                key: ValueKey('doctor-${result.id}'),
                result: result,
                connectionStatus: connStatus,
                onConnect: () => onConnect(result),
                onTap: () =>
                    context.push(AppRouter.doctorPublicProfilePath(result.id)),
              );
            },
          ),
        );
    }
  }
}
