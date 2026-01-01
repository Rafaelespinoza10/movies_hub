import 'package:dio/dio.dart';

import 'package:cinemapedia_app/infrastructure/models/movieDb/models.dart';
import 'package:cinemapedia_app/infrastructure/mappers/movie_mapper.dart';
import 'package:cinemapedia_app/domain/datasources/movies_datasource.dart';
import 'package:cinemapedia_app/config/constants/environment.dart';
import 'package:cinemapedia_app/domain/entities/movie.dart';
import 'package:cinemapedia_app/domain/entities/video.dart';

class MovieDbDatasource extends MoviesDatasource {
  final dio = Dio(
    BaseOptions(
      baseUrl: "https://api.themoviedb.org/3",
      queryParameters: {
        'api_key': Environment.theMovieDbKey,
        'language': Environment.language,
      },
    ),
  );

  @override
  Future<List<Movie>> getNowPlayingMovies({int page = 1}) async {
    final response = await dio.get(
      '/movie/now_playing',
      queryParameters: {'page': page},
    );
    return _jsonToMovies(response.data);
  }

  @override
  Future<List<Movie>> getPopularMovies({int page = 1}) async {
    final response = await dio.get(
      '/movie/popular',
      queryParameters: {'page': page},
    );
    return _jsonToMovies(response.data);
  }

  @override
  Future<List<Movie>> getUpcomingMovies({int page = 1}) async {
    final response = await dio.get(
      '/movie/upcoming',
      queryParameters: {'page': page},
    );
    return _jsonToMovies(response.data);
  }

  @override
  Future<List<Movie>> getTopRatedMovies({int page = 1}) async {
    final response = await dio.get(
      '/movie/top_rated',
      queryParameters: {'page': page},
    );
    return _jsonToMovies(response.data);
  }

  @override
  Future<List<Movie>> getMoviesByGenre({
    required int genreId,
    int page = 1,
  }) async {
    final response = await dio.get(
      '/discover/movie',
      queryParameters: {'page': page, 'with_genres': genreId},
    );
    return _jsonToMovies(response.data);
  }

  @override
  Future<Movie> getMovieById({required String movieId}) async {
    final response = await dio.get('/movie/$movieId');
    if (response.statusCode != 200) {
      throw Exception('Error getting movie by id: $movieId');
    }
    final movieDetails = MovieDetails.fromJson(response.data);
    final movie = MovieMapper.movieDetailsToEntity(movieDetails);
    return movie;
  }

  @override
  Future<List<Movie>> searchMovies(String query) async {
    if (query.isEmpty) return [];
    final response = await dio.get(
      '/search/movie',
      queryParameters: {'query': query},
    );
    return _jsonToMovies(response.data);
  }

  @override
  Future<List<Movie>> getMoviesByYear({required int year, int page = 1}) async {
    final response = await dio.get(
      '/discover/movie',
      queryParameters: {
        'page': page,
        'primary_release_year': year,
        'sort_by': 'popularity.desc',
      },
    );
    return _jsonToMovies(response.data);
  }

  @override
  Future<List<Movie>> getMovieByDecade({
    required int startYear,
    int page = 1,
  }) async {
    final endYear = startYear + 9;
    final response = await dio.get(
      '/discover/movie',
      queryParameters: {
        'page': page,
        'primary_release_date.gte': '$startYear-01-01',
        'primary_release_date.lte': '$endYear-12-31',
        'sort_by': 'popularity.desc',
      },
    );
    return _jsonToMovies(response.data);
  }

  @override
  Future<List<Movie>> getTrendingMovies({int page = 1}) async {
    final response = await dio.get(
      '/trending/movie/week',
      queryParameters: {'page': page},
    );
    return _jsonToMovies(response.data);
  }

  @override
  Future<List<Movie>> getAwardWinningMovies({int page = 1}) async {
    final response = await dio.get(
      '/discover/movie',
      queryParameters: {
        'page': page,
        'vote_average.gte': 7.5,
        'vote_count.gte': 1000,
        'sort_by': 'vote_average.desc',
      },
    );
    return _jsonToMovies(response.data);
  }

  @override
  Future<List<Movie>> getMoviesWithFilters({
    int? genreId,
    int? year,
    double? minRating,
    String? language,
    int page = 1,
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'sort_by': 'popularity.desc',
    };

    if (genreId != null) queryParams['with_genres'] = genreId;
    if (year != null) queryParams['primary_release_year'] = year;
    if (minRating != null) queryParams['vote_average.gte'] = minRating;
    if (language != null) queryParams['with_original_language'] = language;

    final response = await dio.get(
      '/discover/movie',
      queryParameters: queryParams,
    );
    return _jsonToMovies(response.data);
  }

  @override
  Future<List<Video>> getMovieVideos({required String movieId}) async {
    try {
      final response = await dio.get('/movie/$movieId/videos');
      if (response.statusCode != 200 || response.data == null) {
        return [];
      }
      final videoResponse = VideoResponse.fromJson(response.data);
      // Filtrar solo trailers de YouTube
      return videoResponse.results
          .where((video) => 
              video.site.toLowerCase() == 'youtube' && 
              (video.type.toLowerCase() == 'trailer' || video.type.toLowerCase() == 'teaser'))
          .map((video) => Video(
                id: video.id,
                key: video.key,
                name: video.name,
                site: video.site,
                type: video.type,
                official: video.official,
              ))
          .toList();
    } catch (e) {
      return [];
    }
  }

  @override
  Future<List<Movie>> getSimilarMovies({required String movieId, int page = 1}) async {
    try {
      final response = await dio.get(
        '/movie/$movieId/similar',
        queryParameters: {'page': page},
      );
      if (response.statusCode != 200 || response.data == null) {
        return [];
      }
      return _jsonToMovies(response.data);
    } catch (e) {
      return [];
    }
  }

  List<Movie> _jsonToMovies(Map<String, dynamic> json) {
    final movieDbResponse = MovieDbResponse.fromJson(json);
    final List<Movie> movies = movieDbResponse.results
        .where(
          (movie) =>
              movie.posterPath != 'no-poster' || movie.backdropPath != '',
        )
        .map((movie) => MovieMapper.movieDBToEntity(movie))
        .toList();
    return movies;
  }
}
