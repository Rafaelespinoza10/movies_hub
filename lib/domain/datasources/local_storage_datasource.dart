
import 'package:cinemapedia_app/domain/entities/movie.dart';

abstract class LocalStorageDatasource {
  Future<void> toggleFavorite(Movie movie);
  Future<bool> isFavorite(int movieId);
  Future<List<Movie>> loadFavorites({
    int limit = 10,
    int offset = 0,
  });
  Future<void> clearAllFavorites();
}