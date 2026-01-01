import 'package:cinemapedia_app/domain/entities/movie.dart';
import 'package:cinemapedia_app/presentation/providers/movies/movies_repository_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final similarMoviesProvider = FutureProvider.family<List<Movie>, String>((ref, movieId) async {
  final repository = ref.watch(movieRepositoryProvider);
  return await repository.getSimilarMovies(movieId: movieId);
});
