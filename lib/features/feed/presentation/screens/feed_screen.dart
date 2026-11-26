import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/app_refresh_indicator.dart';
import '../../../../core/widgets/loading_indicators.dart';
import '../../../../core/widgets/state_views.dart';
import '../../application/feed_controller.dart';
import '../widgets/post_card.dart';
import 'compose_post_sheet.dart';

class FeedScreen extends ConsumerStatefulWidget {
  const FeedScreen({super.key});

  @override
  ConsumerState<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends ConsumerState<FeedScreen> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(feedControllerProvider.notifier).loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(feedControllerProvider);
    final notifier = ref.read(feedControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.feedTitle),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.menu),
            onSelected: (route) => context.push(route),
            itemBuilder: (context) => [
              PopupMenuItem(
                value: AppRoutes.account,
                child: Text(l10n.accountHomeTitle),
              ),
              PopupMenuItem(
                value: AppRoutes.demoDashboard,
                child: Text(l10n.demoDashboardTitle),
              ),
            ],
          ),
        ],
      ),
      body: AppRefreshIndicator(
        onRefresh: notifier.refresh,
        child: _buildBody(state, notifier, l10n),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          builder: (_) => const ComposePostSheet(),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBody(
    FeedState state,
    FeedController notifier,
    AppLocalizations l10n,
  ) {
    if (state.isLoadingInitial) {
      return ListView.builder(
        itemCount: 4,
        itemBuilder: (_, _) => const SkeletonPostCard(),
      );
    }

    if (state.failure != null && state.posts.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: 400,
            child: ErrorView(
              failure: state.failure!,
              onRetry: notifier.refresh,
            ),
          ),
        ],
      );
    }

    if (state.posts.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: 400,
            child: EmptyView(
              message: l10n.feedEmpty,
              subtitle: l10n.feedEmptySubtitle,
              icon: Icons.dynamic_feed_outlined,
            ),
          ),
        ],
      );
    }

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: state.posts.length + (state.isLoadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == state.posts.length) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircleLoader(size: 24)),
          );
        }
        return PostCard(post: state.posts[index]);
      },
    );
  }
}
