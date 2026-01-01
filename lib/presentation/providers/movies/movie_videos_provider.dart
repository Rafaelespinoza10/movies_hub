import 'package:cinemapedia_app/domain/entities/video.dart';
import 'package:cinemapedia_app/presentation/providers/movies/movies_repository_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final movieVideosProvider = FutureProvider.family<List<Video>, String>((ref, movieId) async {
  final repository = ref.watch(movieRepositoryProvider);
  return await repository.getMovieVideos(movieId: movieId);
});
