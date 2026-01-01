import 'package:cinemapedia_app/presentation/providers/storage/favorite_movies_provider.dart';
import 'package:cinemapedia_app/presentation/widgets/shared/movies_masonry.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class FavoritesViews extends ConsumerStatefulWidget {
  const FavoritesViews({super.key});
  @override
  ConsumerState<FavoritesViews> createState() => _FavoritesViewsState();
}

class _FavoritesViewsState extends ConsumerState<FavoritesViews> {

  @override
  void initState() {
    ref.read(favoriteMoviesProvider.notifier).loadNextPage();
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {

    final favoritesMoviesMap = ref.watch(favoriteMoviesProvider);
    final favoritesMovies = favoritesMoviesMap.values.toList();
   
    return  Scaffold(
      body: MoviesMasonry(
        movies: favoritesMovies,
        loadNextPage: () => ref.read(favoriteMoviesProvider.notifier).loadNextPage(),
      ),
    );
  }
}