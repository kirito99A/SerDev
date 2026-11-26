import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../../core/network/api_failure.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_refresh_indicator.dart';
import '../../../../core/widgets/loading_indicators.dart';
import '../../../../core/widgets/state_views.dart';
import '../../application/posts_controller.dart';
import '../../../profile/application/profile_providers.dart';
import '../widgets/post_card.dart';
import '../widgets/posts_drawer.dart';

class PostsScreen extends ConsumerStatefulWidget {
  const PostsScreen({super.key});

  @override
  ConsumerState<PostsScreen> createState() => _PostsScreenState();
}

class _PostsScreenState extends ConsumerState<PostsScreen> {
  final _scrollController = ScrollController();
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        ref.read(postsControllerProvider.notifier).loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(postsControllerProvider);
    final controller = ref.read(postsControllerProvider.notifier);
    final profile = ref.watch(myProfileProvider).asData?.value;

    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/icon/app_logo_launcher.png',
              width: 32,
              height: 32,
            ),
            const SizedBox(width: 8),
            ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(
                colors: [AppColors.primary, AppColors.accent],
              ).createShader(bounds),
              child: const Text(
                'SyrianDevs',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 20,
                ),
              ),
            ),
          ],
        ),
        leading: Builder(
          builder: (_) => IconButton(
            tooltip: 'Menu',
            onPressed: () => _scaffoldKey.currentState?.openEndDrawer(),
            icon: const Icon(Icons.menu),
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Notifications',
            onPressed: () => context.push(AppRoutes.notifications),
            icon: const Icon(Icons.notifications_none),
          ),
          Container(
            margin: const EdgeInsetsDirectional.only(end: 8),
            decoration: BoxDecoration(
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.45),
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: IconButton(
              tooltip: 'Create post',
              onPressed: () => _showComposer(context),
              icon: const Icon(Icons.add),
              color: AppColors.primary,
              visualDensity: VisualDensity.compact,
            ),
          ),
        ],
      ),
      endDrawer: PostsDrawer(profile: profile),
      body: AppRefreshIndicator(
        onRefresh: controller.refresh,
        child: _body(state, controller, l10n),
      ),
    );
  }

  Widget _body(
    PostsState state,
    PostsController controller,
    AppLocalizations l10n,
  ) {
    if (state.isLoading) {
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
              onRetry: controller.refresh,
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
      itemBuilder: (_, index) => index == state.posts.length
          ? const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircleLoader(size: 24)),
            )
          : PostCard(post: state.posts[index]),
    );
  }

  void _showComposer(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _ComposePostSheet(),
    );
  }
}

class _ComposePostSheet extends ConsumerStatefulWidget {
  const _ComposePostSheet();

  @override
  ConsumerState<_ComposePostSheet> createState() => _ComposePostSheetState();
}

class _ComposePostSheetState extends ConsumerState<_ComposePostSheet> {
  final _title = TextEditingController();
  final _content = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _content.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.feedComposeTitle,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          TextField(
            controller: _title,
            decoration: InputDecoration(labelText: l10n.feedPostTitleLabel),
          ),
          TextField(
            controller: _content,
            maxLines: 5,
            decoration: InputDecoration(labelText: l10n.feedPostContentLabel),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _saving ? null : _publish,
            child: _saving
                ? const CircularProgressIndicator()
                : Text(l10n.feedPublish),
          ),
        ],
      ),
    );
  }

  Future<void> _publish() async {
    if (_title.text.trim().isEmpty || _content.text.trim().isEmpty) return;
    setState(() => _saving = true);
    final result = await ref
        .read(postsControllerProvider.notifier)
        .createPost(title: _title.text.trim(), content: _content.text.trim());
    if (!mounted) return;
    setState(() => _saving = false);
    if (result is ApiSuccess<void>) Navigator.pop(context);
  }
}
