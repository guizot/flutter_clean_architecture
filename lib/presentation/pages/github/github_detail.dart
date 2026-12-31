import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/github_user_detail.dart';
import '../../../injector.dart';
import '../../core/constant/routes_values.dart';
import '../../core/mixins/share_mixin.dart';
import '../../core/theme/zinc_palette.dart';
import 'cubit/github_detail_cubit.dart';
import 'cubit/github_detail_state.dart';

class GithubDetailWrapperProvider extends StatelessWidget {
  const GithubDetailWrapperProvider({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<GithubDetailCubit>()..loadDetail(id),
      child: GithubDetailPage(username: id),
    );
  }
}

class GithubDetailPage extends StatelessWidget with ShareMixin {
  const GithubDetailPage({super.key, required this.username});
  final String username;

  bool _isCenterTitle() {
    if (kIsWeb) return true;
    return defaultTargetPlatform == TargetPlatform.iOS;
  }

  EdgeInsetsGeometry? _titlePadding() {
    if (kIsWeb || defaultTargetPlatform == TargetPlatform.iOS) {
      return const EdgeInsets.symmetric(vertical: 16);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GithubDetailCubit, GithubDetailState>(
      listener: (context, state) {
        if (state is GithubDetailLoaded && state.feedbackMessage != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.feedbackMessage!)));
          context.read<GithubDetailCubit>().clearFeedback();
        }
      },
      builder: (context, state) {
        final loaded = state is GithubDetailLoaded ? state : null;
        final detail = loaded?.detail;
        final colorScheme = Theme.of(context).colorScheme;
        final brightness = Theme.of(context).brightness;

        return Scaffold(
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                expandedHeight: 250.0,
                backgroundColor: ZincPalette.zinc900,
                foregroundColor: ZincPalette.zinc50,
                iconTheme: const IconThemeData(color: ZincPalette.zinc50),
                systemOverlayStyle: SystemUiOverlayStyle(
                  statusBarColor: Colors.transparent,
                  statusBarIconBrightness: Brightness.light,
                  statusBarBrightness: Brightness.dark,
                  systemNavigationBarColor: Colors.transparent,
                  systemNavigationBarDividerColor: Colors.transparent,
                  systemNavigationBarIconBrightness:
                      brightness == Brightness.dark
                          ? Brightness.light
                          : Brightness.dark,
                  systemNavigationBarContrastEnforced: false,
                ),
                shape: Border(
                  bottom: BorderSide(color: colorScheme.outlineVariant, width: 1),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(
                    detail?.displayName ?? username,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: ZincPalette.zinc50,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  centerTitle: _isCenterTitle(),
                  titlePadding: _titlePadding(),
                  background: detail != null && detail.avatarUrl.isNotEmpty
                      ? Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.network(
                              detail.avatarUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Center(
                                child: Icon(
                                  Icons.person,
                                  size: 72,
                                  color: ZincPalette.zinc400,
                                ),
                              ),
                            ),
                            const DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Color(0x8A09090B),
                                    Color(0x1409090B),
                                    Color(0xB309090B),
                                  ],
                                  stops: [0.0, 0.45, 1.0],
                                ),
                              ),
                            ),
                          ],
                        )
                      : const ColoredBox(color: ZincPalette.zinc900),
                ),
                actions: [
                  if (loaded != null) ...[
                    IconButton(
                      icon: const Icon(Icons.share, size: 24),
                      tooltip: 'Share profile',
                      onPressed: () {
                        shareText(
                          'GITHUB: ${loaded.detail.login} - URL: ${loaded.detail.htmlUrl}',
                        );
                      },
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: IconButton(
                        icon: Icon(
                          loaded.isFavorite
                              ? Icons.favorite
                              : Icons.favorite_outline,
                          color: loaded.isFavorite
                              ? ZincPalette.favoriteColor(brightness)
                              : ZincPalette.zinc50,
                          size: 26,
                        ),
                        tooltip: loaded.isFavorite
                            ? 'Remove from favorites'
                            : 'Add to favorites',
                        onPressed: () =>
                            context.read<GithubDetailCubit>().toggleFavorite(),
                      ),
                    ),
                  ],
                ],
              ),
              SliverToBoxAdapter(
                child: switch (state) {
                  GithubDetailLoading() => const SizedBox(
                      height: 300,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(),
                            SizedBox(height: 16),
                            Text('Loading...'),
                          ],
                        ),
                      ),
                    ),
                  GithubDetailError(message: final message) => Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          const SizedBox(height: 48),
                          Icon(
                            Icons.error_outline,
                            size: 48,
                            color: colorScheme.error,
                          ),
                          const SizedBox(height: 12),
                          Text(message, textAlign: TextAlign.center),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () => context
                                .read<GithubDetailCubit>()
                                .loadDetail(username),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  GithubDetailLoaded(detail: final userDetail) =>
                    _DetailBody(detail: userDetail),
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({required this.detail});
  final GithubUserDetail detail;

  @override
  Widget build(BuildContext context) {
    final infoEntries = <(String, String)>[
      if (detail.company != null) ('Company', detail.company!),
      if (detail.location != null) ('Location', detail.location!),
      if (detail.blog != null) ('Website', detail.blog!),
      if (detail.email != null) ('Email', detail.email!),
      if (detail.twitterUsername != null)
        ('Twitter / X', '@${detail.twitterUsername!}'),
      if (detail.type != null) ('Account Type', detail.type!),
      if (detail.createdAt != null && detail.createdAt!.length >= 10)
        ('Joined', detail.createdAt!.substring(0, 10)),
    ];

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        20 + MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            detail.displayName,
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            '@${detail.login}',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          if (detail.bio != null) ...[
            const SizedBox(height: 12),
            Text(detail.bio!, style: Theme.of(context).textTheme.bodyLarge),
          ],
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _StatTile(label: 'Followers', value: detail.followers),
                  _StatTile(label: 'Following', value: detail.following),
                  _StatTile(label: 'Repos', value: detail.publicRepos),
                  _StatTile(label: 'Gists', value: detail.publicGists),
                ],
              ),
            ),
          ),
          if (detail.htmlUrl.isNotEmpty) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () {
                  Navigator.pushNamed(
                    context,
                    RoutesValues.webView,
                    arguments: detail.htmlUrl,
                  );
                },
                icon: const Icon(Icons.open_in_browser),
                label: const Text('Open in Browser'),
              ),
            ),
          ],
          if (infoEntries.isNotEmpty) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (int i = 0; i < infoEntries.length; i++) ...[
                      Text(
                        infoEntries[i].$1,
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        infoEntries[i].$2,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      if (i < infoEntries.length - 1) ...[
                        const SizedBox(height: 10),
                        const Divider(height: 1),
                        const SizedBox(height: 10),
                      ],
                    ],
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value});
  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          '$value',
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      ],
    );
  }
}
