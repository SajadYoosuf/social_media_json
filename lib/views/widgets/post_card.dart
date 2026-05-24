import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/post_model.dart';
import '../../data/models/user_model.dart';
import 'user_avatar.dart';

/// A Twitter/X-style post card used in the feed.
class PostCard extends StatefulWidget {
  final PostModel post;
  final UserModel? author;
  final VoidCallback? onTap;
  final VoidCallback? onAuthorTap;

  const PostCard({
    super.key,
    required this.post,
    this.author,
    this.onTap,
    this.onAuthorTap,
  });

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard>
    with SingleTickerProviderStateMixin {
  bool _liked = false;
  late AnimationController _likeController;
  late Animation<double> _likeScale;

  @override
  void initState() {
    super.initState();
    _likeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _likeScale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.35), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.35, end: 1.0), weight: 50),
    ]).animate(CurvedAnimation(parent: _likeController, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _likeController.dispose();
    super.dispose();
  }

  void _toggleLike() {
    setState(() => _liked = !_liked);
    _likeController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final author = widget.author;
    final post = widget.post;

    return InkWell(
      onTap: widget.onTap,
      splashColor: AppColors.primary.withValues(alpha: 0.05),
      highlightColor: AppColors.primary.withValues(alpha: 0.03),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(color: AppColors.divider, width: 0.5),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Avatar
            GestureDetector(
              onTap: widget.onAuthorTap,
              child: UserAvatar(
                avatarUrl: author?.avatarUrl,
                initials: author?.initials ?? '?',
                radius: 22,
              ),
            ),
            const SizedBox(width: 12),
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Author row
                  _AuthorRow(author: author, post: post, onAuthorTap: widget.onAuthorTap),
                  const SizedBox(height: 6),
                  // Post title (bold headline)
                  Text(
                    post.formattedTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      height: 1.4,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  // Post body
                  Text(
                    post.formattedBody,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.5,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 12),
                  // Action bar
                  _ActionBar(
                    post: post,
                    liked: _liked,
                    likeScale: _likeScale,
                    onLike: _toggleLike,
                    onComment: widget.onTap,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AuthorRow extends StatelessWidget {
  final UserModel? author;
  final PostModel post;
  final VoidCallback? onAuthorTap;

  const _AuthorRow({
    required this.author,
    required this.post,
    this.onAuthorTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onAuthorTap,
      child: Row(
        children: [
          Flexible(
            child: Text(
              author?.name ?? 'Unknown User',
              style: theme.textTheme.titleSmall?.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              '@${author?.username ?? 'unknown'}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            '· ${_timeAgo(post.id)}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  /// Generates a deterministic fake timestamp from post id.
  String _timeAgo(int id) {
    final options = ['2m', '15m', '1h', '3h', '12h', '1d', '2d'];
    return options[id % options.length];
  }
}

class _ActionBar extends StatelessWidget {
  final PostModel post;
  final bool liked;
  final Animation<double> likeScale;
  final VoidCallback? onLike;
  final VoidCallback? onComment;

  const _ActionBar({
    required this.post,
    required this.liked,
    required this.likeScale,
    this.onLike,
    this.onComment,
  });

  @override
  Widget build(BuildContext context) {
    final likeCount = post.likeCount + (liked ? 1 : 0);

    return Row(
      children: [
        _ActionButton(
          icon: Icons.chat_bubble_outline_rounded,
          label: '5',
          color: AppColors.comment,
          onTap: onComment,
        ),
        const SizedBox(width: 20),
        _ActionButton(
          icon: Icons.repeat_rounded,
          label: post.repostCount.toString(),
          color: AppColors.retweet,
        ),
        const SizedBox(width: 20),
        // Animated like button
        GestureDetector(
          onTap: onLike,
          child: Row(
            children: [
              ScaleTransition(
                scale: likeScale,
                child: Icon(
                  liked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  color: liked ? AppColors.like : AppColors.textMuted,
                  size: 18,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                likeCount.toString(),
                style: TextStyle(
                  color: liked ? AppColors.like : AppColors.textMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        const Spacer(),
        _ActionButton(
          icon: Icons.bookmark_border_rounded,
          label: '',
          color: AppColors.textMuted,
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: AppColors.textMuted, size: 18),
          if (label.isNotEmpty) ...[
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
