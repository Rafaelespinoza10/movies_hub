import 'package:cinemapedia_app/domain/entities/movie.dart';
import 'package:cinemapedia_app/presentation/providers/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';


final movieInformationProvider = StateNotifierProvider<MovieMapNotifier, Map<String, Movie>>((ref) {
  final movieRepository = ref.watch(movieRepositoryProvider);
  return MovieMapNotifier(
    getMovieById: (movieId) => movieRepository.getMovieById(movieId: movieId),
  );
});


typedef GetMovieCallback = Future<Movie> Function(String movieId);


class MovieMapNotifier extends StateNotifier<Map<String, Movie>> {
  final GetMovieCallback getMovieById;

  MovieMapNotifier({
    required this.getMovieById,
  }) : super({});

  Future<void> loadMovie(String movieId) async {
    if (state[movieId] != null) return;
    final movie = await getMovieById(movieId);
    // implement caching with created at state
    state = {...state, movieId: movie};
  }
}