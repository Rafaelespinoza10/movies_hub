import 'package:cinemapedia_app/config/database/database.dart';
import 'package:cinemapedia_app/domain/datasources/local_storage_datasource.dart';
import 'package:cinemapedia_app/domain/entities/movie.dart';
import 'package:drift/drift.dart' as drift;

class DriftLocalDatasource implements LocalStorageDatasource {
  final AppDatabase db;

  DriftLocalDatasource([AppDatabase? databaseToUse])
    : db = databaseToUse ?? database;

  @override
  Future<void> toggleFavorite(Movie movie) async {
    final isFavorite = await this.isFavorite(movie.id);
    if (isFavorite) {
      final deleteQuery = db.delete(db.favoriteMovies)
        ..where((table) => table.movieId.equals(movie.id));
      await deleteQuery.go();
      return;
    }
    await db
        .into(db.favoriteMovies)
        .insert(
          FavoriteMoviesCompanion.insert(
            movieId: movie.id,
            backdropPath: movie.backdropPath,
            originalTitle: movie.originalTitle,
            posterPath: movie.posterPath,
            title: movie.title,
            voteAverage: drift.Value(movie.voteAverage),
            genreIds: drift.Value(movie.genreIds.join(',')),
            releaseDate: drift.Value(movie.releaseDate),
          ),
        );
  }

  @override
  Future<bool> isFavorite(int movieId) async {
    // build the query
    final query = db.select(db.favoriteMovies)
      ..where((table) => table.movieId.equals(movieId));
    // execute the query
    final result = await query.getSingleOrNull();

    // return the result
    return result != null;
  }

  @override
  Future<List<Movie>> loadFavorites({int limit = 10, int offset = 0}) async {
    
    final query = db.select(db.favoriteMovies)
    ..limit(limit, offset: offset);
    
    final result = await query.get();

    final movies = result.map((row) {
      // Parsear genreIds desde string separado por comas
      final genreIdsList = row.genreIds.isNotEmpty
          ? row.genreIds.split(',').where((id) => id.isNotEmpty).toList()
          : <String>[];
      
      return Movie(
        adult: false,
        backdropPath: row.backdropPath,
        genreIds: genreIdsList,
        id: row.movieId,
        originalLanguage: '',
        originalTitle: row.originalTitle,
        overview: '',
        popularity: 0,
        posterPath: row.posterPath,
        releaseDate: row.releaseDate ?? DateTime.now(),
        title: row.title,
        video: false,
        voteAverage: row.voteAverage,
        voteCount: 0,
      );
    }).toList();
    
    return movies;
  }

  // Método para eliminar todos los favoritos
  Future<void> clearAllFavorites() async {
    await db.delete(db.favoriteMovies).go();
  }
}
