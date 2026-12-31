import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_clean_architecture/domain/entities/github_user.dart';
import 'package:flutter_clean_architecture/presentation/core/widget/github/item_github.dart';
import 'package:flutter_clean_architecture/presentation/core/widget/list_skeleton.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import '../../../injector.dart';
import '../../core/constant/routes_values.dart';
import '../../core/mixins/share_mixin.dart';
import 'cubit/github_cubit.dart';

class GithubListWrapperProvider extends StatelessWidget {
  const GithubListWrapperProvider({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<GithubCubit>(),
      child: const GithubListPage(title: 'GitHub List'),
    );
  }
}

class GithubListPage extends StatefulWidget {
  const GithubListPage({super.key, required this.title});
  final String title;

  @override
  State<GithubListPage> createState() => _GithubListPageState();
}

class _GithubListPageState extends State<GithubListPage> with ShareMixin {
  final TextEditingController searchController = TextEditingController();
  late final PagingController<int, GithubUser> pagingController =
      PagingController<int, GithubUser>(
    getNextPageKey: (state) {
      if (state.keys.isEmpty) return 1;
      final lastPage = state.pages.lastOrNull;
      if (lastPage == null || lastPage.length < pageSize) return null;
      return state.keys.last + 1;
    },
    fetchPage: fetchData,
  );
  Timer? debounceController;
  bool isSearch = false;
  String queryName = '';
  final int pageSize = 10;
  final FocusNode focusNode = FocusNode();

  @override
  void initState() {
    searchController.addListener(_onSearchChanged);
    super.initState();
  }

  void _onSearchChanged() {
    final nextQuery = searchController.text.trim().toLowerCase();
    if (nextQuery == queryName) return;

    debounceController?.cancel();
    debounceController = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      queryName = nextQuery;
      pagingController.refresh();
    });
  }

  Future<List<GithubUser>> fetchData(int pageKey) async {
    return BlocProvider.of<GithubCubit>(context).searchUser(
      query: queryName,
      page: pageKey,
      pageSize: pageSize,
    );
  }

  void searchMode() {
    setState(() {
      isSearch = !isSearch;
    });
    if (!isSearch) {
      searchController.clear();
      focusNode.unfocus();
    } else {
      focusNode.requestFocus();
    }
  }

  void favoriteList() {
    Navigator.pushNamed(context, RoutesValues.githubFavorite);
  }

  @override
  void dispose() {
    searchController.removeListener(_onSearchChanged);
    pagingController.dispose();
    searchController.dispose();
    debounceController?.cancel();
    focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          if (!isSearch)
            IconButton(
              icon: const Icon(Icons.favorite_outline, size: 24),
              tooltip: 'List Favorite',
              onPressed: favoriteList,
            ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              icon: Icon(isSearch ? Icons.close : Icons.search, size: 24),
              tooltip: isSearch ? 'Close' : 'Search',
              onPressed: searchMode,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          if (isSearch)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: ValueListenableBuilder<TextEditingValue>(
                valueListenable: searchController,
                builder: (context, value, _) {
                  final colorScheme = Theme.of(context).colorScheme;
                  return TextField(
                    focusNode: focusNode,
                    controller: searchController,
                    textInputAction: TextInputAction.search,
                    style: TextStyle(
                      fontSize: 15,
                      color: colorScheme.onSurface,
                    ),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: colorScheme.surface,
                      prefixIcon: Icon(
                        Icons.search,
                        size: 20,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      suffixIcon: value.text.isNotEmpty
                          ? IconButton(
                              icon: Icon(
                                Icons.cancel,
                                size: 18,
                                color: colorScheme.onSurfaceVariant,
                              ),
                              tooltip: 'Clear search',
                              onPressed: () => searchController.clear(),
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide(color: colorScheme.outline),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide(color: colorScheme.outline),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide(color: colorScheme.onSurface),
                      ),
                      hintText: 'Search GitHub users...',
                      hintStyle: TextStyle(
                        fontSize: 15,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 16,
                      ),
                      isDense: true,
                    ),
                  );
                },
              ),
            ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => Future.sync(() => pagingController.refresh()),
              child: PagingListener<int, GithubUser>(
          controller: pagingController,
          builder: (context, state, fetchNextPage) =>
              PagedListView<int, GithubUser>.separated(
            state: state,
            fetchNextPage: fetchNextPage,
            padding: EdgeInsets.fromLTRB(
              16,
              12,
              16,
              12 + MediaQuery.paddingOf(context).bottom,
            ),
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            builderDelegate: PagedChildBuilderDelegate<GithubUser>(
              itemBuilder: (context, item, index) {
                final colorScheme = Theme.of(context).colorScheme;
                return Slidable(
                  key: ValueKey(item.id),
                  closeOnScroll: true,
                  endActionPane: ActionPane(
                    motion: const ScrollMotion(),
                    children: [
                      SlidableAction(
                        onPressed: (_) {
                          shareText(
                            'GITHUB: ${item.login} - URL: ${item.htmlUrl}',
                          );
                        },
                        backgroundColor: colorScheme.primary,
                        foregroundColor: colorScheme.onPrimary,
                        borderRadius: BorderRadius.circular(14),
                        icon: Icons.share,
                        label: 'Share',
                      ),
                    ],
                  ),
                  child: ItemGithub(
                    title: item.login,
                    subtitle: item.htmlUrl,
                    url: item.avatarUrl,
                    onTap: () => Navigator.pushNamed(
                      context,
                      RoutesValues.githubDetail,
                      arguments: item.login,
                    ),
                  ),
                );
              },
              firstPageProgressIndicatorBuilder: (_) => const ListSkeleton(),
              firstPageErrorIndicatorBuilder: (context, error) =>
                  _ErrorStateWidget(
                message: error.toString(),
                onRetry: pagingController.refresh,
              ),
              newPageErrorIndicatorBuilder: (context, error) => Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(
                      error.toString(),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: fetchNextPage,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
              noItemsFoundIndicatorBuilder: (context) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.search_off,
                        size: 48,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'No users found',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Try another username or pull down to refresh.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
        ],
      ),
    );
  }
}

class _ErrorStateWidget extends StatelessWidget {
  const _ErrorStateWidget({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onRetry,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
