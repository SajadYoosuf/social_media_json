import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../viewmodels/users_viewmodel.dart';
import '../../viewmodels/user_profile_viewmodel.dart';
import '../../viewmodels/view_state.dart';
import '../widgets/user_card.dart';
import '../widgets/app_error_widget.dart';
import '../widgets/no_network_banner.dart';
import 'user_profile_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  late UsersViewModel _viewModel;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _viewModel = context.read<UsersViewModel>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewModel.loadUsers();
    });
    _searchController.addListener(() {
      _viewModel.search(_searchController.text);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Column(
        children: [
          const NoNetworkBanner(),
          Expanded(
            child: Consumer<UsersViewModel>(
              builder: (context, vm, _) {
                return CustomScrollView(
                  slivers: [
                    // App bar
                    SliverAppBar(
                      floating: true,
                      snap: true,
                      backgroundColor: AppColors.background.withValues(alpha: 0.95),
                      title: const Text('Explore'),
                      bottom: PreferredSize(
                        preferredSize: const Size.fromHeight(60),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                          child: _SearchBar(controller: _searchController),
                        ),
                      ),
                    ),

                    // Loading
                    if (vm.state == ViewState.loading)
                      const SliverFillRemaining(
                        child: Center(
                          child: CircularProgressIndicator(color: AppColors.primary),
                        ),
                      )

                    // Error
                    else if (vm.state == ViewState.error)
                      SliverFillRemaining(
                        child: AppErrorWidget(
                          error: vm.error,
                          onRetry: () => _viewModel.loadUsers(),
                        ),
                      )

                    // Users list
                    else ...[
                      // Section header
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                        sliver: SliverToBoxAdapter(
                          child: Text(
                            vm.searchQuery.isEmpty
                                ? 'People to Follow'
                                : '${vm.filteredUsers.length} result${vm.filteredUsers.length == 1 ? '' : 's'}',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),

                      if (vm.filteredUsers.isEmpty)
                        SliverFillRemaining(
                          child: Center(
                            child: Text(
                              'No users found',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: AppColors.textMuted,
                              ),
                            ),
                          ),
                        )
                      else
                        SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final user = vm.filteredUsers[index];
                              return UserCard(
                                user: user,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ChangeNotifierProvider(
                                        create: (_) => UserProfileViewModel(),
                                        child: UserProfileScreen(
                                          userId: user.id,
                                          cachedUser: user,
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                            childCount: vm.filteredUsers.length,
                          ),
                        ),

                      const SliverPadding(padding: EdgeInsets.only(bottom: 80)),
                    ],
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  const _SearchBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.cardBorder, width: 0.5),
      ),
      child: TextField(
        controller: controller,
        style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
        decoration: const InputDecoration(
          hintText: 'Search people...',
          hintStyle: TextStyle(color: AppColors.textMuted, fontSize: 14),
          prefixIcon: Icon(Icons.search_rounded, color: AppColors.textMuted, size: 20),
          suffixIcon: _ClearButton(),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }
}

class _ClearButton extends StatelessWidget {
  const _ClearButton();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<UsersViewModel>();
    if (vm.searchQuery.isEmpty) return const SizedBox.shrink();
    return IconButton(
      icon: const Icon(Icons.close_rounded, color: AppColors.textMuted, size: 18),
      onPressed: () {
        // Clear is handled via controller listener in parent
        final controller = (context
                .findAncestorWidgetOfExactType<_SearchBar>()
                ?.controller);
        controller?.clear();
      },
    );
  }
}
