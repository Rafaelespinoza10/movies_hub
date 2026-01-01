import 'package:cinemapedia_app/domain/entities/movie.dart';
import 'package:cinemapedia_app/domain/entities/video.dart';

abstract class MoviesDatasource {
  Future<List<Movie>> getNowPlayingMovies({int page = 1});
  Future<List<Movie>> getPopularMovies({int page = 1});
  Future<List<Movie>> getUpcomingMovies({int page = 1});
  Future<List<Movie>> getTopRatedMovies({int page = 1});
  Future<List<Movie>> getMoviesByGenre({ required int genreId, int page = 1});
  Future<Movie> getMovieById({ required String movieId });
  Future<List<Movie>> searchMovies(String query);
  Future<List<Movie>> getMoviesByYear({ required int year, int page = 1 });
  Future<List<Movie>> getMovieByDecade({ required int startYear, int page = 1 });
  Future<List<Movie>> getTrendingMovies({ int page = 1 });
  Future<List<Movie>> getAwardWinningMovies({ int page = 1 });
  Future<List<Movie>> getMoviesWithFilters({
  int? genreId,
  int? year,
  double? minRating,
  String? language,
  int page = 1,
});
  Future<List<Video>> getMovieVideos({ required String movieId });
  Future<List<Movie>> getSimilarMovies({ required String movieId, int page = 1 });
  


}