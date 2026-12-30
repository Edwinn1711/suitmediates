import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/user_provider.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/screen_header.dart';
import '../../widgets/status_message.dart';
import '../../widgets/user_list_item.dart';

class ThirdScreen extends StatefulWidget {
  const ThirdScreen({super.key});

  @override
  State<ThirdScreen> createState() => _ThirdScreenState();
}

class _ThirdScreenState extends State<ThirdScreen> {
  /// Distance from the bottom at which the next page is requested.
  static const double _loadMoreThreshold = 200;

  final ScrollController _scrollController = ScrollController();
  late final UserProvider _userProvider;

  @override
  void initState() {
    super.initState();
    _userProvider = context.read<UserProvider>();
    _userProvider.addListener(_scheduleLoadMoreCheck);
    _scrollController.addListener(_loadMoreIfNeeded);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _userProvider.loadInitial(),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Rechecks after a rotation or window resize.
    MediaQuery.sizeOf(context);
    _scheduleLoadMoreCheck();
  }

  @override
  void dispose() {
    _userProvider.removeListener(_scheduleLoadMoreCheck);
    _scrollController.dispose();
    super.dispose();
  }

  /// A first page shorter than the screen never scrolls, so the position is
  /// also checked after every layout that can change it.
  void _scheduleLoadMoreCheck() {
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadMoreIfNeeded());
  }

  void _loadMoreIfNeeded() {
    if (!mounted || !_scrollController.hasClients) return;
    // After a failure the user decides when to try again.
    if (_userProvider.loadMoreError != null) return;
    if (_scrollController.position.extentAfter < _loadMoreThreshold) {
      _userProvider.loadMore();
    }
  }

  Future<void> _refresh() async {
    await _userProvider.refresh();
    if (!mounted) return;
    final error = _userProvider.error;
    // Without users the error is already shown on the screen itself.
    if (error == null || _userProvider.users.isEmpty) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(error.message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const ScreenHeader(title: AppStrings.thirdScreenTitle),
      body: Consumer<UserProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) return const LoadingWidget();
          return RefreshIndicator(
            color: AppColors.primary,
            backgroundColor: AppColors.background,
            onRefresh: _refresh,
            child: provider.users.isEmpty
                ? _buildStatus(provider)
                : _buildList(provider),
          );
        },
      ),
    );
  }

  Widget _buildStatus(UserProvider provider) {
    final error = provider.error;
    // Nothing has been requested yet: the first load starts after this frame.
    if (error == null && provider.currentPage == 0) {
      return const LoadingWidget();
    }
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: error == null
              ? StatusMessage(
                  icon: Icons.people_outline,
                  title: AppStrings.emptyTitle,
                  description: AppStrings.emptyDescription,
                  onRetry: provider.loadInitial,
                )
              : StatusMessage(
                  icon: Icons.cloud_off,
                  title: AppStrings.errorTitle,
                  description: error.message,
                  onRetry: provider.loadInitial,
                ),
        ),
      ],
    );
  }

  Widget _buildList(UserProvider provider) {
    final users = provider.users;
    final hasFooter = provider.isLoadingMore || provider.loadMoreError != null;

    return ListView.builder(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        20,
        14,
        20,
        14 + MediaQuery.paddingOf(context).bottom,
      ),
      itemCount: users.length + (hasFooter ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == users.length) return _LoadMoreFooter(provider: provider);
        final user = users[index];
        return UserListItem(
          key: ValueKey(user.id),
          user: user,
          onTap: () => Navigator.of(context).pop(user),
        );
      },
    );
  }
}

class _LoadMoreFooter extends StatelessWidget {
  const _LoadMoreFooter({required this.provider});

  final UserProvider provider;

  @override
  Widget build(BuildContext context) {
    final error = provider.loadMoreError;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: error == null
          ? const LoadingWidget(size: 24)
          : Column(
              children: [
                Text(
                  error.message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                TextButton(
                  onPressed: provider.loadMore,
                  child: const Text(AppStrings.retry),
                ),
              ],
            ),
    );
  }
}
