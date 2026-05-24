import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/comment_model.dart';
import 'user_avatar.dart';

/// A single comment row styled like a threaded reply.
class CommentTile extends StatelessWidget {
  final CommentModel comment;
  final bool showConnector;

  const CommentTile({
    super.key,
    required this.comment,
    this.showConnector = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar column with optional thread connector
          Column(
            children: [
              UserAvatar(
                avatarUrl: comment.avatarUrl,
                initials: comment.initials,
                radius: 18,
              ),
              if (showConnector)
                Container(
                  width: 2,
                  height: 30,
                  color: AppColors.cardBorder,
                  margin: const EdgeInsets.only(top: 4),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Author row
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        comment.email.split('@').first,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '· ${_fakeTime(comment.id)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                // Comment name as subtitle
                Text(
                  comment.name,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.primary,
                    fontStyle: FontStyle.italic,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                // Body
                Text(
                  comment.body.replaceAll('\n', ' '),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 8),
                // Mini action row
                Row(
                  children: [
                    Icon(Icons.favorite_border_rounded,
                        color: AppColors.textMuted, size: 15),
                    const SizedBox(width: 4),
                    Text(
                      '${(comment.id * 3) % 50 + 1}',
                      style: theme.textTheme.labelSmall,
                    ),
                    const SizedBox(width: 16),
                    Icon(Icons.reply_rounded,
                        color: AppColors.textMuted, size: 15),
                    const SizedBox(width: 4),
                    Text(
                      'Reply',
                      style: theme.textTheme.labelSmall,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _fakeTime(int id) {
    const options = ['1m', '8m', '30m', '2h', '5h', '1d'];
    return options[id % options.length];
  }
}
