// lib/presentation/views/movies/discover_view.dart

import 'package:cinemapedia_app/domain/entities/movie.dart';
import 'package:cinemapedia_app/presentation/providers/providers.dart';
import 'package:cinemapedia_app/presentation/widgets/widgets.dart';
import 'package:cinemapedia_app/presentation/delegates/filter_movie_delegate.dart';
import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DiscoverView extends ConsumerStatefulWidget {
  const DiscoverView({super.key});

  @override
  ConsumerState<DiscoverView> createState() => _DiscoverViewState();
}

class _DiscoverViewState extends ConsumerState<DiscoverView> {
  @override
  void initState() {
    super.initState();
    // Cargar datos iniciales
    ref.read(trendingMoviesProvider.notifier).loadNextPage();
    ref.read(awardWinningMoviesProvider.notifier).loadNextPage();
    ref.read(eightiesMoviesProvider.notifier).loadNextPage();
    ref.read(ninetiesMoviesProvider.notifier).loadNextPage();
    ref.read(twoThousandsMoviesProvider.notifier).loadNextPage();
    ref.read(twoThousandsTenMoviesProvider.notifier).loadNextPage();
    ref.read(twoThousandsTwentyMoviesProvider.notifier).loadNextPage();
  }

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        // AppBar personalizado
        SliverAppBar(
          pinned: true,
          floating: false,
          expandedHeight: 100,
          collapsedHeight: 100,
          toolbarHeight: 100,
          flexibleSpace: FlexibleSpaceBar(title: const CustomAppBar()),
        ),

        // Sección de búsqueda avanzada
        SliverToBoxAdapter(
          child: FadeInDown(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Consumer(
                builder: (context, ref, child) {
                  return FilledButton.icon(
                    onPressed: () {
                      showSearch<Movie?>(
                        context: context,
                        delegate: FilterMovieDelegate(
                          filterMovies: ({
                            int? genreId,
                            int? year,
                            double? minRating,
                            String? language,
                          }) async {
                            await ref.read(filteredMoviesProvider.notifier).searchWithFilters(
                              genreId: genreId,
                              year: year,
                              minRating: minRating,
                              language: language,
                            );
                          },
                          ref: ref,
                        ),
                      );
                    },
                    icon: const Icon(Icons.tune_rounded),
                    label: const Text('Advanced Filters'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      minimumSize: const Size(double.infinity, 50),
                    ),
                  );
                },
              ),
            ),
          ),
        ),

        // Trending Now
        SliverToBoxAdapter(
          child: FadeInUp(
            delay: const Duration(milliseconds: 100),
            child: Consumer(
              builder: (context, ref, child) {
                final trendingMovies = ref.watch(trendingMoviesProvider);
                return MovieHorizontalListView(
                  movies: trendingMovies,
                  title: 'Trending Now',
                  subtitle: 'Most popular this week',
                  loadNextPage: () => ref.read(trendingMoviesProvider.notifier).loadNextPage(),
                );
              },
            ),
          ),
        ),

        // Award Winners
        SliverToBoxAdapter(
          child: FadeInUp(
            delay: const Duration(milliseconds: 200),
            child: Consumer(
              builder: (context, ref, child) {
                final awardMovies = ref.watch(awardWinningMoviesProvider);
                return MovieHorizontalListView(
                  movies: awardMovies,
                  title: 'Award Winners',
                  subtitle: 'Highest rated movies',
                  loadNextPage: () => ref.read(awardWinningMoviesProvider.notifier).loadNextPage(),
                );
              },
            ),
          ),
        ),

        // Movies by Decade
        SliverToBoxAdapter(
          child: FadeInUp(
            delay: const Duration(milliseconds: 300),
            child: _SectionHeader(
              title: 'Movies by Decade',
              subtitle: 'Explore classics from different eras',
              icon: Icons.history_rounded,
            ),
          ),
        ),

        // 80s
        SliverToBoxAdapter(
          child: _DecadeSection(
            title: '1980s',
            provider: eightiesMoviesProvider,
            delay: 400,
          ),
        ),

        // 90s
        SliverToBoxAdapter(
          child: _DecadeSection(
            title: '1990s',
            provider: ninetiesMoviesProvider,
            delay: 500,
          ),
        ),

        // 2000s
        SliverToBoxAdapter(
          child: _DecadeSection(
            title: '2000s',
            provider: twoThousandsMoviesProvider,
            delay: 600,
          ),
        ),

        // 2010s
        SliverToBoxAdapter(
          child: _DecadeSection(
            title: '2010s',
            provider: twoThousandsTenMoviesProvider,
            delay: 700,
          ),
        ),

        // 2020s
        SliverToBoxAdapter(
          child: _DecadeSection(
            title: '2020s',
            provider: twoThousandsTwentyMoviesProvider,
            delay: 800,
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 60)),
      ],
    );
  }
}

// Widget para el header de sección
class _SectionHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const _SectionHeader({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [colors.primary, colors.secondary],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: colors.onPrimary, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Widget para sección de década
class _DecadeSection extends ConsumerWidget {
  final String title;
  final StateNotifierProvider<MoviesNotifier, List<Movie>> provider;
  final int delay;

  const _DecadeSection({
    required this.title,
    required this.provider,
    required this.delay,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final movies = ref.watch(provider);

    return FadeInUp(
      delay: Duration(milliseconds: delay),
      child: MovieHorizontalListView(
        movies: movies,
        title: title,
        subtitle: 'Classic movies from the $title',
        loadNextPage: () => ref.read(provider.notifier).loadNextPage(),
      ),
    );
  }
}

