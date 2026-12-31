import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import '../../../domain/entities/user_github.dart';
import '../../../injector.dart';
import '../../core/constant/routes_values.dart';
import '../../core/mixins/share_mixin.dart';
import '../../core/widget/github/item_github.dart';
import 'cubit/github_favorite_cubit.dart';
import 'cubit/github_favorite_state.dart';

class GithubFavoriteWrapperProvider extends StatelessWidget {
  const GithubFavoriteWrapperProvider({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<GithubFavoriteCubit>()..watchFavorites(),
      child: const GithubFavoritePage(title: 'GitHub Favorites'),
    );
  }
}

class GithubFavoritePage extends StatelessWidget with ShareMixin {
  const GithubFavoritePage({super.key, required this.title});
  final String title;

  Future<void> _deleteWithUndo(BuildContext context, UserGithub user) async {
    final cubit = context.read<GithubFavoriteCubit>();
    await cubit.deleteFavorite(user);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Removed ${user.login} from favorites'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              cubit.restoreFavorite(user);
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: BlocBuilder<GithubFavoriteCubit, GithubFavoriteState>(
        builder: (context, state) {
          return switch (state) {
            GithubFavoriteLoading() => const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Loading...'),
                  ],
                ),
              ),
            GithubFavoriteEmpty() => Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.favorite_border,
                        size: 48,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'No favorite users yet',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tap the heart icon on a user profile to save them here.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            GithubFavoriteError(message: final message) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(message, textAlign: TextAlign.center),
                ),
              ),
            GithubFavoriteLoaded(users: final users) => RefreshIndicator(
                onRefresh: () => context.read<GithubFavoriteCubit>().refresh(),
                child: ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    16,
                    12,
                    16,
                    12 + MediaQuery.paddingOf(context).bottom,
                  ),
                  itemCount: users.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final user = users[index];
                    final colorScheme = Theme.of(context).colorScheme;
                    return Slidable(
                      key: ValueKey(user.id),
                      closeOnScroll: true,
                      endActionPane: ActionPane(
                        motion: const ScrollMotion(),
                        children: [
                          SlidableAction(
                            onPressed: (_) {
                              shareText(
                                'GITHUB: ${user.login} - URL: ${user.htmlUrl}',
                              );
                            },
                            backgroundColor: colorScheme.primary,
                            foregroundColor: colorScheme.onPrimary,
                            borderRadius: BorderRadius.circular(14),
                            icon: Icons.share,
                            label: 'Share',
                          ),
                          SlidableAction(
                            onPressed: (_) => _deleteWithUndo(context, user),
                            backgroundColor: colorScheme.error,
                            foregroundColor: colorScheme.onError,
                            borderRadius: BorderRadius.circular(14),
                            icon: Icons.delete,
                            label: 'Delete',
                          ),
                        ],
                      ),
                      child: ItemGithub(
                        title: user.login,
                        subtitle: user.htmlUrl,
                        url: user.avatarUrl,
                        onTap: () => Navigator.pushNamed(
                          context,
                          RoutesValues.githubDetail,
                          arguments: user.login,
                        ),
                      ),
                    );
                  },
                ),
              ),
          };
        },
      ),
    );
  }
}
