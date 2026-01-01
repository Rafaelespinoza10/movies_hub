import 'package:cinemapedia_app/domain/entities/movie.dart';
import 'package:cinemapedia_app/infrastructure/models/movieDb/models.dart';

class MovieMapper {
  static Movie movieDBToEntity(MovieMovieDB movie) => Movie(
    adult: movie.adult,
    backdropPath: (movie.backdropPath != '')
        ? 'https://image.tmdb.org/t/p/w500${movie.backdropPath}'
        : 'https://motivatevalmorgan.com/wp-content/uploads/2016/06/default-movie.jpg',
    genreIds: movie.genreIds.map((e) => e.toString()).toList(),
    id: movie.id,
    originalLanguage: movie.originalLanguage,
    originalTitle: movie.originalTitle,
    overview: movie.overview,
    popularity: movie.popularity,
    posterPath: (movie.posterPath != '')
        ? 'https://image.tmdb.org/t/p/w500${movie.posterPath}'
        : 'no-poster',
    releaseDate: movie.releaseDate != null ? movie.releaseDate! : DateTime.now(),
    title: movie.title,
    video: movie.video,
    voteAverage: movie.voteAverage,
    voteCount: movie.voteCount,
  );


  static Movie movieDetailsToEntity(MovieDetails movie) => Movie(
    adult: movie.adult,
    backdropPath: (movie.backdropPath != '')
        ? 'https://image.tmdb.org/t/p/w500${movie.backdropPath}'
        : 'https://motivatevalmorgan.com/wp-content/uploads/2016/06/default-movie.jpg',
    genreIds: movie.genres.map((e) => e.name).toList(),
    id: movie.id,
    originalLanguage: movie.originalLanguage,
    originalTitle: movie.originalTitle,
    overview: movie.overview,
    popularity: movie.popularity,
    posterPath: (movie.posterPath != '')
        ? 'https://image.tmdb.org/t/p/w500${movie.posterPath}'
        : 'https://motivatevalmorgan.com/wp-content/uploads/2016/06/default-movie.jpg',
    releaseDate: movie.releaseDate != null ? movie.releaseDate! : DateTime.now(),
    title: movie.title,
    video: movie.video,
    voteAverage: movie.voteAverage,
    voteCount: movie.voteCount,
  );
}
