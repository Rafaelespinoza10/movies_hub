import 'package:cinemapedia_app/domain/entities/cast.dart';
import 'package:cinemapedia_app/presentation/providers/cast/actors_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';



// Provider de actores por película
final actorsMovieProvider = StateNotifierProvider<ActorsMovieNotifier, Map<String, List<Actor>>>((ref) {
  final castRepository = ref.watch(castRepositoryProvider);
  return ActorsMovieNotifier(
    getActorsById: (movieId) => castRepository.getMovieCastByMovieId(movieId: movieId),
  );
});

typedef GetActorsCallback = Future<List<Actor>> Function(String movieId);

class ActorsMovieNotifier extends StateNotifier<Map<String, List<Actor>>> {
  final GetActorsCallback getActorsById;

  ActorsMovieNotifier({
    required this.getActorsById,
  }) : super({});

  Future<void> loadActors(String movieId) async {
    if (state[movieId] != null) return;
    final actors = await getActorsById(movieId);
    // implement caching with created at state
    state = {...state, movieId: actors};
  }
}