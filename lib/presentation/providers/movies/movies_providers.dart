import 'package:cinemapedia_app/presentation/providers/movies/movies_repository_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cinemapedia_app/domain/entities/movie.dart';

final nowPlayingMoviesProvider =
    StateNotifierProvider<MoviesNotifier, List<Movie>>((ref) {
      final fetchMoreMovies = ref.watch( movieRepositoryProvider).getNowPlayingMovies;
      return MoviesNotifier(
        fetchMoreMovies: fetchMoreMovies,
      );
});

final popularMoviesProvider =
    StateNotifierProvider<MoviesNotifier, List<Movie>>((ref) {
      final fetchMoreMovies = ref.watch( movieRepositoryProvider).getPopularMovies;
      return MoviesNotifier(
        fetchMoreMovies: fetchMoreMovies,
      );
});

final upcomingMoviesProvider =
    StateNotifierProvider<MoviesNotifier, List<Movie>>((ref) {
      final fetchMoreMovies = ref.watch( movieRepositoryProvider).getUpcomingMovies;
      return MoviesNotifier(
        fetchMoreMovies: fetchMoreMovies,
      );
});

final topRatedMoviesProvider =
    StateNotifierProvider<MoviesNotifier, List<Movie>>((ref) {
      final fetchMoreMovies = ref.watch( movieRepositoryProvider).getTopRatedMovies;
      return MoviesNotifier(
        fetchMoreMovies: fetchMoreMovies,
      );
});


final dramaMoviesProvider =
    StateNotifierProvider<MoviesNotifier, List<Movie>>((ref) {
      Future<List<Movie>> fetchMoreMovies({int page = 1}) => 
        ref.watch(movieRepositoryProvider).getMoviesByGenre(genreId: 18, page: page);
      return MoviesNotifier(
        fetchMoreMovies: fetchMoreMovies,
      );
});

final comedyMoviesProvider =
    StateNotifierProvider<MoviesNotifier, List<Movie>>((ref) {
      Future<List<Movie>> fetchMoreMovies({int page = 1}) => 
        ref.watch(movieRepositoryProvider).getMoviesByGenre(genreId: 35, page: page);
      return MoviesNotifier(
        fetchMoreMovies: fetchMoreMovies,
      );
});

final animatedMoviesProvider =
    StateNotifierProvider<MoviesNotifier, List<Movie>>((ref) {
      Future<List<Movie>> fetchMoreMovies({int page = 1}) => 
        ref.watch(movieRepositoryProvider).getMoviesByGenre(genreId: 16, page: page);
      return MoviesNotifier(
        fetchMoreMovies: fetchMoreMovies,
      );
});

final actionMoviesProvider =
    StateNotifierProvider<MoviesNotifier, List<Movie>>((ref) {
      Future<List<Movie>> fetchMoreMovies({int page = 1}) => 
        ref.watch(movieRepositoryProvider).getMoviesByGenre(genreId: 28, page: page);
      return MoviesNotifier(
        fetchMoreMovies: fetchMoreMovies,
      );
});

final horrorMoviesProvider =
    StateNotifierProvider<MoviesNotifier, List<Movie>>((ref) {
      Future<List<Movie>> fetchMoreMovies({int page = 1}) => 
        ref.watch(movieRepositoryProvider).getMoviesByGenre(genreId: 27, page: page);
      return MoviesNotifier(
        fetchMoreMovies: fetchMoreMovies,
      );
});

typedef MovieCallback = Future<List<Movie>> Function({int page});

class MoviesNotifier extends StateNotifier<List<Movie>> {
  int currentPage = 0;
  bool isLoading = false;
  MovieCallback fetchMoreMovies;
  MoviesNotifier({required this.fetchMoreMovies}) : super([]);

  Future<void> loadNextPage() async {
    if (isLoading) return;
    isLoading = true;
    currentPage++;
    final List<Movie> movies = await fetchMoreMovies(page: currentPage);
    state = [...state, ...movies];
    await Future.delayed(const Duration(milliseconds: 300));
    isLoading = false;
  } 
}
