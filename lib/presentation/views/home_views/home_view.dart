import 'package:cinemapedia_app/presentation/providers/providers.dart';
import 'package:cinemapedia_app/presentation/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';


class HomeView extends ConsumerStatefulWidget {
  const HomeView({super.key});

  @override
  ConsumerState<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends ConsumerState<HomeView> {
  @override
  void initState() {
    super.initState();
    ref.read(nowPlayingMoviesProvider.notifier).loadNextPage();
    ref.read(popularMoviesProvider.notifier).loadNextPage();
    ref.read(upcomingMoviesProvider.notifier).loadNextPage();
    ref.read(topRatedMoviesProvider.notifier).loadNextPage();
    ref.read(dramaMoviesProvider.notifier).loadNextPage();
    ref.read(comedyMoviesProvider.notifier).loadNextPage();
    ref.read(animatedMoviesProvider.notifier).loadNextPage();
    ref.read(actionMoviesProvider.notifier).loadNextPage();
    ref.read(horrorMoviesProvider.notifier).loadNextPage();
  }

  @override
  Widget build(BuildContext context) {

    final firstInitialLoading = ref.watch(firstInitialLoadingProvider);

    if (firstInitialLoading) {
      return const FullScreenLoader();
    }

    final nowPlayingMovies = ref.watch(nowPlayingMoviesProvider);
    final moviesSlideshow = ref.watch(moviesSlideshowProvider);
    final popularMovies = ref.watch(popularMoviesProvider);
    final upcomingMovies = ref.watch(upcomingMoviesProvider);
    final topRatedMovies = ref.watch(topRatedMoviesProvider);
    final dramaMovies = ref.watch(dramaMoviesProvider);
    final comedyMovies = ref.watch(comedyMoviesProvider);
    final animatedMovies = ref.watch(animatedMoviesProvider);
    final actionMovies = ref.watch(actionMoviesProvider);
    final horrorMovies = ref.watch(horrorMoviesProvider);


    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          floating: false,
          expandedHeight: 80,
          collapsedHeight: 80,
          toolbarHeight: 80,
          flexibleSpace: FlexibleSpaceBar(
            title: const CustomAppBar(),
          )
        ),
        SliverList(
          delegate: SliverChildBuilderDelegate((context, index) {
            return Column(
              children: [
                MoviesSlideshow(movies: moviesSlideshow),
                
                MovieHorizontalListView(
                  movies: nowPlayingMovies,
                  title: 'In Theaters',
                  subtitle: DateFormat('EEEE, MMMM d').format(DateTime.now()),
                  loadNextPage: () {
                    ref.read(nowPlayingMoviesProvider.notifier).loadNextPage();
                  },
                ),
                MovieHorizontalListView(
                  movies: upcomingMovies,
                  title: 'Coming Soon',
                  subtitle: DateFormat('MMMM yyyy').format(DateTime.now()),
                  loadNextPage: () {
                    ref.read(upcomingMoviesProvider.notifier).loadNextPage();
                  },
                ),
                MovieHorizontalListView(
                  movies: popularMovies,
                  title: 'Popular',
                  //subtitle: 'The most popular movies',
                  loadNextPage: () {
                    ref.read(popularMoviesProvider.notifier).loadNextPage();
                  },
                ),
                MovieHorizontalListView(
                  movies: topRatedMovies,
                  title: 'Best rated',
                  subtitle: 'The best rated movies',
                  loadNextPage: () {
                    ref.read(topRatedMoviesProvider.notifier).loadNextPage();
                  },
                ),
                MovieHorizontalListView(
                  movies: actionMovies,
                  title: 'Action',
                  subtitle: 'The best action movies',
                  loadNextPage: () {
                    ref.read(actionMoviesProvider.notifier).loadNextPage();
                  },
                ),
                MovieHorizontalListView(
                  movies: dramaMovies,
                  title: 'Drama',
                  subtitle: 'The best drama movies',
                  loadNextPage: () {
                    ref.read(dramaMoviesProvider.notifier).loadNextPage();
                  },
                ),
                MovieHorizontalListView(
                  movies: comedyMovies,
                  title: 'Comedy',
                  subtitle: 'The best comedy movies',
                  loadNextPage: () {
                    ref.read(comedyMoviesProvider.notifier).loadNextPage();
                  },
                ),
                MovieHorizontalListView(
                  movies: animatedMovies,
                  title: 'Animated',
                  subtitle: 'The best animated movies',
                  loadNextPage: () {
                    ref.read(animatedMoviesProvider.notifier).loadNextPage();
                  },
                ),
                MovieHorizontalListView(
                  movies: horrorMovies,
                  title: 'Horror',
                  subtitle: 'The best horror movies',
                  loadNextPage: () {
                    ref.read(horrorMoviesProvider.notifier).loadNextPage();
                  },
                ),
                const SizedBox(height: 60),
              ],
            );
          }, childCount: 1),
        ),
      ],
    );
  }
}
