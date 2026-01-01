

import 'package:cinemapedia_app/domain/entities/movie.dart';
import 'package:cinemapedia_app/domain/repositories/local_storage_datasource.dart';
import 'package:cinemapedia_app/presentation/providers/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final favoriteMoviesProvider = StateNotifierProvider<StorageNotifierProvider, Map<int, Movie>>((ref){ 
  final localStorageRepository = ref.watch(localStorageRepositoryProvider);

  return StorageNotifierProvider(localStorageRepository: localStorageRepository);
});


class StorageNotifierProvider extends StateNotifier<Map<int, Movie>> {
  int page = 0;
  final LocalStorageRepository localStorageRepository;

  StorageNotifierProvider({required this.localStorageRepository}) : super({});

  Future<List<Movie>> loadNextPage() async {
    final movies = await localStorageRepository.loadFavorites(
      limit:10,
      offset: page * 10,
    );
    page++;
    
    final tempMovies = <int, Movie>{};
    for (var movie in movies){
      tempMovies[movie.id] = movie;
    }
    state = {...state, ...tempMovies};

    return movies;
  }


  Future<void> toggleFavoriteMovie(Movie movie) async {
    final isFavorite = await localStorageRepository.isFavorite(movie.id);
    await localStorageRepository.toggleFavorite(movie);

    if ( isFavorite ) {
      state.remove(movie.id);
      state = {...state};
      return;
    }
    state = {...state, movie.id: movie};
  }



}