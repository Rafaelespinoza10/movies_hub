
import 'package:cinemapedia_app/domain/datasources/movies_datasource.dart';
import 'package:cinemapedia_app/domain/entities/movie.dart';
import 'package:cinemapedia_app/domain/entities/video.dart';
import 'package:cinemapedia_app/domain/repositories/movies_repository.dart';

class MovieRepositoryImplementation extends MoviesRepository {

  final MoviesDatasource datasource;

  MovieRepositoryImplementation(this.datasource);
  
  @override
  Future<List<Movie>> getNowPlayingMovies({int page = 1}) async {
    return datasource.getNowPlayingMovies(page: page);
  }

  @override
  Future<List<Movie>> getPopularMovies({int page = 1}) async {
    return datasource.getPopularMovies(page: page);
  }

  @override
  Future<List<Movie>> getUpcomingMovies({int page = 1}) async {
    return datasource.getUpcomingMovies(page: page);
  }
  @override
  Future<List<Movie>> getTopRatedMovies({int page = 1}) async {
    return datasource.getTopRatedMovies(page: page);
  }
  @override
  Future<List<Movie>> getMoviesByGenre({ required int genreId, int page = 1}) async {
    return datasource.getMoviesByGenre(genreId: genreId, page: page);
  }
  @override
  Future<Movie> getMovieById({ required String movieId }) async {
    return await datasource.getMovieById(movieId: movieId);
  }
  @override
  Future<List<Movie>> searchMovies(String query) async {
    return datasource.searchMovies(query);
  }
  
  @override
  Future<List<Movie>> getAwardWinningMovies({int page = 1}) {
    return datasource.getAwardWinningMovies(page: page);
  }
  
  @override
  Future<List<Movie>> getMovieByDecade({required int startYear, int page = 1}) {
    return datasource.getMovieByDecade(startYear: startYear, page: page);
  }
  
  @override
  Future<List<Movie>> getMoviesByYear({required int year, int page = 1}) {
    return datasource.getMoviesByYear(year: year, page: page);
  }
  
  @override
  Future<List<Movie>> getMoviesWithFilters({int? genreId, int? year, double? minRating, String? language, int page = 1}) {
    return datasource.getMoviesWithFilters(genreId: genreId, year: year, minRating: minRating, language: language, page: page);
  }
  
  @override
  Future<List<Movie>> getTrendingMovies({int page = 1}) {
    return datasource.getTrendingMovies(page: page);
  }
  
  @override
  Future<List<Video>> getMovieVideos({required String movieId}) {
    return datasource.getMovieVideos(movieId: movieId);
  }
  
  @override
  Future<List<Movie>> getSimilarMovies({required String movieId, int page = 1}) {
    return datasource.getSimilarMovies(movieId: movieId, page: page);
  }
}