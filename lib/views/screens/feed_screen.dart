import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../viewmodels/feed_viewmodel.dart';
import '../../viewmodels/post_detail_viewmodel.dart';
import '../widgets/post_card.dart';
import '../widgets/shimmer_post_card.dart';
import '../widgets/app_error_widget.dart';
import '../widgets/no_network_banner.dart';
import 'post_detail_screen.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  late FeedViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = context.read<FeedViewModel>();
    SchedulerBindingUtil.postFrame(() => _viewModel.loadFeed());
  }

  Future<void> _onRefresh() => _viewModel.loadFeed(isRefresh: true);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Network status banner
          const NoNetworkBanner(),
          // Main content
          Expanded(
            child: Consumer<FeedViewModel>(
              builder: (context, vm, _) {
                // Loading state → shimmer
                if (vm.state == ViewState.loading) {
                  return const ShimmerFeedList();
                }

                // Error state
                if (vm.state == ViewState.error) {
                  return AppErrorWidget(
                    error: vm.error,
                    onRetry: () => _viewModel.loadFeed(),
                  );
                }

                // Success state
                return RefreshIndicator(
                  onRefresh: _onRefresh,
                  color: AppColors.primary,
                  backgroundColor: AppColors.surface,
                  child: CustomScrollView(
                    slivers: [
                      // Sticky header
                      SliverAppBar(
                        floating: true,
                        snap: true,
                        backgroundColor: AppColors.background.withValues(alpha: 0.95),
                        title: Row(
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [AppColors.primary, AppColors.primaryLight],
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.bolt_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'Pulse',
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        actions: [
                          IconButton(
                            icon: const Icon(Icons.tune_rounded,
                                color: AppColors.textSecondary),
                            onPressed: () {},
                          ),
                        ],
                        bottom: const PreferredSize(
                          preferredSize: Size.fromHeight(0.5),
                          child: Divider(height: 0.5),
                        ),
                      ),

                      // Posts list
                      SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final post = vm.posts[index];
                            final author = vm.userForPost(post.userId);
                            return PostCard(
                              post: post,
                              author: author,
                              onTap: () => _openDetail(context, vm, index),
                              onAuthorTap: () => _openProfile(context, vm, post.userId),
                            );
                          },
                          childCount: vm.posts.length,
                        ),
                      ),

                      // Bottom padding
                      const SliverPadding(padding: EdgeInsets.only(bottom: 80)),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _openDetail(BuildContext context, FeedViewModel vm, int index) {
    final post = vm.posts[index];
    final author = vm.userForPost(post.userId);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider(
          create: (_) => PostDetailViewModel(),
          child: PostDetailScreen(
            postId: post.id,
            cachedPost: post,
            cachedUser: author,
          ),
        ),
      ),
    );
  }

  void _openProfile(BuildContext context, FeedViewModel vm, int userId) {
    final user = vm.userForPost(userId);
    Navigator.pushNamed(
      context,
      '/profile',
      arguments: {'userId': userId, 'cachedUser': user},
    );
  }
}

// Small utility to schedule a callback after the current frame.
class SchedulerBindingUtil {
  static void postFrame(VoidCallback callback) {
    WidgetsBinding.instance.addPostFrameCallback((_) => callback());
  }
}
