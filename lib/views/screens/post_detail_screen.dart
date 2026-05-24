import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/post_model.dart';
import '../../data/models/user_model.dart';
import '../../viewmodels/post_detail_viewmodel.dart';
import '../../viewmodels/view_state.dart';
import '../widgets/user_avatar.dart';
import '../widgets/comment_tile.dart';
import '../widgets/app_error_widget.dart';

class PostDetailScreen extends StatefulWidget {
  final int postId;
  final PostModel? cachedPost;
  final UserModel? cachedUser;

  const PostDetailScreen({
    super.key,
    required this.postId,
    this.cachedPost,
    this.cachedUser,
  });

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PostDetailViewModel>().load(
            widget.postId,
            cachedPost: widget.cachedPost,
            cachedUser: widget.cachedUser,
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Post'),
      ),
      body: Consumer<PostDetailViewModel>(
        builder: (context, vm, _) {
          if (vm.state == ViewState.loading) {
            return const _PostDetailSkeleton();
          }

          if (vm.state == ViewState.error) {
            return AppErrorWidget(
              error: vm.error,
              onRetry: () => context.read<PostDetailViewModel>().load(
                    widget.postId,
                    cachedPost: widget.cachedPost,
                    cachedUser: widget.cachedUser,
                  ),
            );
          }

          if (vm.post == null) return const SizedBox.shrink();

          return CustomScrollView(
            slivers: [
              // Post body section
              SliverToBoxAdapter(
                child: _PostBody(vm: vm),
              ),

              // Comments header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                  child: Row(
                    children: [
                      Text(
                        '${vm.comments.length} Replies',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
              const SliverToBoxAdapter(
                child: Divider(height: 0),
              ),

              // Comments list
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => CommentTile(
                    comment: vm.comments[index],
                    showConnector: index < vm.comments.length - 1,
                  ),
                  childCount: vm.comments.length,
                ),
              ),

              const SliverPadding(padding: EdgeInsets.only(bottom: 80)),
            ],
          );
        },
      ),
    );
  }
}

class _PostBody extends StatelessWidget {
  final PostDetailViewModel vm;
  const _PostBody({required this.vm});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final post = vm.post!;
    final author = vm.author;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.divider, width: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Author row
          Row(
            children: [
              UserAvatar(
                avatarUrl: author?.avatarUrl,
                initials: author?.initials ?? '?',
                radius: 22,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      author?.name ?? 'Unknown User',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '@${author?.username ?? 'unknown'}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              _FollowButton(),
            ],
          ),

          const SizedBox(height: 14),

          // Post title
          Text(
            post.formattedTitle,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 10),

          // Post body
          Text(
            post.body.replaceAll('\n', '\n\n'),
            style: theme.textTheme.bodyLarge?.copyWith(
              color: AppColors.textSecondary,
              height: 1.7,
            ),
          ),
          const SizedBox(height: 16),

          // Timestamp
          Text(
            '4:20 PM · May 24, 2025 · Pulse',
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.textMuted,
            ),
          ),

          const Divider(height: 24),

          // Engagement stats
          Row(
            children: [
              _StatItem(
                count: post.repostCount,
                label: 'Reposts',
              ),
              const SizedBox(width: 20),
              _StatItem(
                count: (post.likeCount / 10).round() + 3,
                label: 'Quotes',
              ),
              const SizedBox(width: 20),
              _StatItem(
                count: post.likeCount + (vm.isLiked ? 1 : 0),
                label: 'Likes',
              ),
            ],
          ),

          const Divider(height: 24),

          // Action bar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              IconButton(
                icon: const Icon(Icons.chat_bubble_outline_rounded,
                    color: AppColors.comment),
                onPressed: () {},
              ),
              IconButton(
                icon: const Icon(Icons.repeat_rounded,
                    color: AppColors.retweet),
                onPressed: () {},
              ),
              // Like with animation
              Consumer<PostDetailViewModel>(
                builder: (context, detailVm, child) => IconButton(
                  icon: Icon(
                    detailVm.isLiked
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    color: detailVm.isLiked ? AppColors.like : AppColors.textSecondary,
                  ),
                  onPressed: () => context.read<PostDetailViewModel>().toggleLike(),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.share_rounded,
                    color: AppColors.textSecondary),
                onPressed: () {},
              ),
              IconButton(
                icon: const Icon(Icons.bookmark_border_rounded,
                    color: AppColors.textSecondary),
                onPressed: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final int count;
  final String label;
  const _StatItem({required this.count, required this.label});

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: '$count ',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          TextSpan(
            text: label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
          ),
        ],
      ),
    );
  }
}

class _FollowButton extends StatefulWidget {
  @override
  State<_FollowButton> createState() => _FollowButtonState();
}

class _FollowButtonState extends State<_FollowButton> {
  bool _following = false;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => _following = !_following),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: _following ? Colors.transparent : AppColors.primary,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _following ? AppColors.primary : Colors.transparent,
          ),
        ),
        child: Text(
          _following ? 'Following' : 'Follow',
          style: TextStyle(
            color: _following ? AppColors.primary : Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

/// Skeleton loader for the post detail screen.
class _PostDetailSkeleton extends StatelessWidget {
  const _PostDetailSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(color: AppColors.primary),
    );
  }
}
