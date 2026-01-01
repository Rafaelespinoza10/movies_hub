import 'package:cinemapedia_app/domain/entities/movie.dart';
import 'package:cinemapedia_app/domain/repositories/movies_repository.dart';
import 'package:cinemapedia_app/presentation/providers/movies/movies_repository_providers.dart';
import 'package:cinemapedia_app/presentation/providers/movies/movies_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';


final trendingMoviesProvider =
    StateNotifierProvider<MoviesNotifier, List<Movie>>((ref) {
      final fetchMoreMovies = ref
          .watch(movieRepositoryProvider)
          .getTrendingMovies;
      return MoviesNotifier(fetchMoreMovies: fetchMoreMovies);
    });

final awardWinningMoviesProvider =
    StateNotifierProvider<MoviesNotifier, List<Movie>>((ref) {
      final fetchMoreMovies = ref
          .watch(movieRepositoryProvider)
          .getAwardWinningMovies;
      return MoviesNotifier(fetchMoreMovies: fetchMoreMovies);
    });

// Provider for 80's movies
final eightiesMoviesProvider =
    StateNotifierProvider<MoviesNotifier, List<Movie>>((ref) {
      Future<List<Movie>> fetchMoreMovies({int page = 1}) => ref
          .watch(movieRepositoryProvider)
          .getMovieByDecade(startYear: 1980, page: page);
      return MoviesNotifier(fetchMoreMovies: fetchMoreMovies);
    });

// Provider for 90's movies
final ninetiesMoviesProvider =
    StateNotifierProvider<MoviesNotifier, List<Movie>>((ref) {
      Future<List<Movie>> fetchMoreMovies({int page = 1}) => ref
          .watch(movieRepositoryProvider)
          .getMovieByDecade(startYear: 1990, page: page);
      return MoviesNotifier(fetchMoreMovies: fetchMoreMovies);
    });

// Provider for 2000's movies
final twoThousandsMoviesProvider =
    StateNotifierProvider<MoviesNotifier, List<Movie>>((ref) {
      Future<List<Movie>> fetchMoreMovies({int page = 1}) => ref
          .watch(movieRepositoryProvider)
          .getMovieByDecade(startYear: 2000, page: page);
      return MoviesNotifier(fetchMoreMovies: fetchMoreMovies);
    });

// Provider for 2010's movies
final twoThousandsTenMoviesProvider =
    StateNotifierProvider<MoviesNotifier, List<Movie>>((ref) {
      Future<List<Movie>> fetchMoreMovies({int page = 1}) => ref
          .watch(movieRepositoryProvider)
          .getMovieByDecade(startYear: 2010, page: page);
      return MoviesNotifier(fetchMoreMovies: fetchMoreMovies);
    });

// Provider for 2020's movies
final twoThousandsTwentyMoviesProvider =
    StateNotifierProvider<MoviesNotifier, List<Movie>>((ref) {
      Future<List<Movie>> fetchMoreMovies({int page = 1}) => ref
          .watch(movieRepositoryProvider)
          .getMovieByDecade(startYear: 2020, page: page);
      return MoviesNotifier(fetchMoreMovies: fetchMoreMovies);
    });

// Provider filter search (it will be dynamic based on the filters selected)
final filteredMoviesProvider =
    StateNotifierProvider<FilteredMoviesNotifier, FilteredMoviesState>((ref) {
      return FilteredMoviesNotifier(ref.watch(movieRepositoryProvider));
    });

// state for the filtered movies
class FilteredMoviesState {
  final List<Movie> movies;
  final bool isLoading;
  final int? genreId;
  final int? year;
  final double? minRating;
  final String? language;

  FilteredMoviesState({
    this.movies = const [],
    this.isLoading = false,
    this.genreId,
    this.year,
    this.minRating,
    this.language,
  });

  FilteredMoviesState copyWith({
    List<Movie>? movies,
    bool? isLoading,
    int? genreId,
    int? year,
    double? minRating,
    String? language,
  }) {
    return FilteredMoviesState(
      movies: movies ?? this.movies,
      isLoading: isLoading ?? this.isLoading,
      genreId: genreId ?? this.genreId,
      year: year ?? this.year,
      minRating: minRating ?? this.minRating,
      language: language ?? this.language,
    );
  }
}

class FilteredMoviesNotifier extends StateNotifier<FilteredMoviesState> {
  final MoviesRepository movieRepository;
  int currentPage = 0;
  bool isLoading = false;

  FilteredMoviesNotifier(this.movieRepository) : super(FilteredMoviesState());

  Future<void> searchWithFilters({
    int? genreId,
    int? year,
    double? minRating,
    String? language,
  }) async {
    if (isLoading) return;

    isLoading = true;
    currentPage = 1;

    state = state.copyWith(
      isLoading: true,
      year: year,
      genreId: genreId,
      minRating: minRating,
      language: language,
      movies: [],
    );
    try {
      final movies = await movieRepository.getMoviesWithFilters(
        genreId: genreId,
        year: year,
        minRating: minRating,
        language: language,
        page: currentPage,
      );

      state = state.copyWith(movies: movies, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
    isLoading = false;
  }

  Future<void> loadNextPage() async {
    if (isLoading || state.movies.isEmpty) return;

    isLoading = true;
    currentPage++;
    try {
      final movies = await movieRepository.getMoviesWithFilters(
        genreId: state.genreId,
        year: state.year,
        minRating: state.minRating,
        language: state.language,
        page: currentPage,
      );
      state = state.copyWith(
        movies: [...state.movies, ...movies],
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
    isLoading = false;
  }
}
