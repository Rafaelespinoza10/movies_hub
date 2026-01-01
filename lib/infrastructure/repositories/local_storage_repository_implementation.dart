import 'package:cinemapedia_app/domain/datasources/local_storage_datasource.dart';
import 'package:cinemapedia_app/domain/entities/movie.dart';
import 'package:cinemapedia_app/domain/repositories/local_storage_datasource.dart';

class LocalStorageRepositoryImplementation implements LocalStorageRepository {
  final LocalStorageDatasource datasource;

  LocalStorageRepositoryImplementation({
    required this.datasource,
  });

  @override
  Future<bool> isFavorite(int movieId) {
    return datasource.isFavorite(movieId);
  }

  @override
  Future<List<Movie>> loadFavorites({int limit = 10, int offset = 0}) {
    return datasource.loadFavorites(limit: limit, offset: offset);
  }

  @override
  Future<void> toggleFavorite(Movie movie) {
    return datasource.toggleFavorite(movie);
  }

  @override
  Future<void> clearAllFavorites() {
    return datasource.clearAllFavorites();
  }
}