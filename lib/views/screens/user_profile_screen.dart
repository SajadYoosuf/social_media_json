import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/user_model.dart';
import '../../viewmodels/user_profile_viewmodel.dart';
import '../../viewmodels/post_detail_viewmodel.dart';
import '../../viewmodels/feed_viewmodel.dart';
import '../widgets/user_avatar.dart';
import '../widgets/post_card.dart';
import '../widgets/app_error_widget.dart';
import '../widgets/stats_chip.dart';
import 'post_detail_screen.dart';

class UserProfileScreen extends StatefulWidget {
  final int userId;
  final UserModel? cachedUser;

  const UserProfileScreen({
    super.key,
    required this.userId,
    this.cachedUser,
  });

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UserProfileViewModel>().load(
            widget.userId,
            cachedUser: widget.cachedUser,
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<UserProfileViewModel>(
        builder: (context, vm, _) {
          if (vm.state == ViewState.loading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          if (vm.state == ViewState.error) {
            return Scaffold(
              appBar: AppBar(),
              body: AppErrorWidget(
                error: vm.error,
                onRetry: () => context
                    .read<UserProfileViewModel>()
                    .load(widget.userId, cachedUser: widget.cachedUser),
              ),
            );
          }

          final user = vm.user;
          if (user == null) return const SizedBox.shrink();

          return NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) => [
              SliverAppBar(
                expandedHeight: 260,
                pinned: true,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded),
                  onPressed: () => Navigator.pop(context),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  background: _ProfileHeader(user: user, postCount: vm.posts.length),
                ),
                bottom: PreferredSize(
                  preferredSize: const Size.fromHeight(0.5),
                  child: Container(
                    height: 0.5,
                    color: AppColors.divider,
                  ),
                ),
              ),
            ],
            body: ListView.builder(
              itemCount: vm.posts.isEmpty ? 1 : vm.posts.length,
              itemBuilder: (context, index) {
                if (vm.posts.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(32),
                    child: Center(
                      child: Text(
                        'No posts yet',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.textMuted,
                            ),
                      ),
                    ),
                  );
                }
                final post = vm.posts[index];
                return PostCard(
                  post: post,
                  author: user,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChangeNotifierProvider(
                          create: (_) => PostDetailViewModel(),
                          child: PostDetailScreen(
                            postId: post.id,
                            cachedPost: post,
                            cachedUser: user,
                          ),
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
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  final UserModel user;
  final int postCount;

  const _ProfileHeader({required this.user, required this.postCount});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1A1040), AppColors.background],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 60, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  UserAvatar(
                    avatarUrl: user.avatarUrl,
                    initials: user.initials,
                    radius: 36,
                    showBorder: true,
                  ),
                  const Spacer(),
                  _EditProfileButton(),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                user.name,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                '@${user.username}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 10),
              // Bio line: company
              Row(
                children: [
                  const Icon(Icons.business_rounded,
                      color: AppColors.textMuted, size: 14),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      user.company.name,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.location_on_rounded,
                      color: AppColors.textMuted, size: 14),
                  const SizedBox(width: 4),
                  Text(
                    user.address.city,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Icon(Icons.link_rounded,
                      color: AppColors.primary, size: 14),
                  const SizedBox(width: 4),
                  Text(
                    user.website,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              // Stats row
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  StatsChip(
                    icon: Icons.article_rounded,
                    label: '$postCount Posts',
                    color: AppColors.primary,
                    backgroundColor: AppColors.primaryContainer,
                  ),
                  StatsChip(
                    icon: Icons.people_rounded,
                    label: '${(user.id * 47) % 800 + 50} Followers',
                    color: AppColors.comment,
                    backgroundColor: AppColors.commentContainer,
                  ),
                  StatsChip(
                    icon: Icons.person_add_rounded,
                    label: '${(user.id * 13) % 200 + 10} Following',
                    color: AppColors.retweet,
                    backgroundColor: AppColors.retweetContainer,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EditProfileButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.cardBorder),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Text(
        'Edit Profile',
        style: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
