import 'package:cinemapedia_app/domain/entities/movie.dart';
import 'package:cinemapedia_app/domain/entities/stats.dart';
import 'package:cinemapedia_app/presentation/providers/storage/favorite_movies_provider.dart';
import 'package:cinemapedia_app/presentation/providers/storage/local_storage_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Mapeo de IDs de géneros a nombres (cuando vienen como números)
final genreIdToName = {
  '28': 'Action',
  '18': 'Drama',
  '35': 'Comedy',
  '16': 'Animation',
  '27': 'Horror',
  '10749': 'Romance',
  '878': 'Sci-Fi',
  '53': 'Thriller',
  '80': 'Crime',
  '99': 'Documentary',
  '14': 'Fantasy',
  '36': 'History',
  '10402': 'Music',
  '9648': 'Mystery',
  '10751': 'Family',
  '10752': 'War',
  '37': 'Western',
};


class StatsState {
  final List<GenreStats> genreStats;
  final List<DecadeStats> decadeStats;
  final List<RaitingDistribution> ratingDistribution;
  final int totalMovies;
  final double overallAverageRating;
  final bool isLoading;
  final bool isEmpty;

  StatsState({
    this.genreStats = const [],
    this.decadeStats = const [],
    this.ratingDistribution = const [],
    this.totalMovies = 0,
    this.overallAverageRating = 0.0,
    this.isLoading = true,
    this.isEmpty = false,
  });

  StatsState copyWith({
    List<GenreStats>? genreStats,
    List<DecadeStats>? decadeStats,
    List<RaitingDistribution>? ratingDistribution,
    int? totalMovies,
    double? overallAverageRating,
    bool? isLoading,
    bool? isEmpty,
  }) {
    return StatsState(
      genreStats: genreStats ?? this.genreStats,
      decadeStats: decadeStats ?? this.decadeStats,
      ratingDistribution: ratingDistribution ?? this.ratingDistribution,
      totalMovies: totalMovies ?? this.totalMovies,
      overallAverageRating: overallAverageRating ?? this.overallAverageRating,
      isLoading: isLoading ?? this.isLoading,
      isEmpty: isEmpty ?? this.isEmpty,
    );
  }
}

// Provider de estadísticas basado en favoritas
final statsProvider = FutureProvider<StatsState>((ref) async {
  // Observar cambios en favoriteMoviesProvider para reactividad
  ref.watch(favoriteMoviesProvider);
  
  // Obtener TODAS las películas favoritas (no solo las primeras 10)
  final localStorageRepository = ref.watch(localStorageRepositoryProvider);
  final allFavorites = <Movie>[];
  
  // Cargar todas las favoritas en lotes
  int offset = 0;
  const limit = 100; // Cargar en lotes de 100
  bool hasMore = true;
  
  while (hasMore) {
    final batch = await localStorageRepository.loadFavorites(
      limit: limit,
      offset: offset,
    );
    
    if (batch.isEmpty) {
      hasMore = false;
    } else {
      allFavorites.addAll(batch);
      offset += limit;
      // Si recibimos menos de lo esperado, no hay más
      if (batch.length < limit) {
        hasMore = false;
      }
    }
  }

  // Si no hay favoritas, retornar estado vacío
  if (allFavorites.isEmpty) {
    return StatsState(
      isLoading: false,
      isEmpty: true,
    );
  }

  // Pequeño delay para evitar cálculos pesados en cada rebuild
  await Future.delayed(const Duration(milliseconds: 50));
  
  final favoriteMovies = allFavorites;

  // Calcular estadísticas de géneros
  final genreCounts = <String, List<Movie>>{};
  
  for (final movie in favoriteMovies) {
    for (final genreId in movie.genreIds) {
      // genreId puede ser un número como string (de MovieMovieDB) o un nombre (de MovieDetails)
      // Intentar primero como nombre, luego como ID
      String genreName;
      if (genreIdToName.containsKey(genreId)) {
        genreName = genreIdToName[genreId]!;
      } else {
        // Si no está en el mapeo, asumir que ya es un nombre (viene de MovieDetails)
        genreName = genreId;
      }
      genreCounts.putIfAbsent(genreName, () => []).add(movie);
    }
  }

  final genreStatsList = genreCounts.entries.map((entry) {
    final movies = entry.value;
    final avgRating = movies.isEmpty
        ? 0.0
        : movies.map((m) => m.voteAverage).reduce((a, b) => a + b) / movies.length;
    
    return GenreStats(
      name: entry.key,
      count: movies.length,
      averageRating: avgRating,
    );
  }).toList()
    ..sort((a, b) => b.count.compareTo(a.count)); // Ordenar por cantidad
  
  // Tomar solo el top 5
  final top5Genres = genreStatsList.take(5).toList();

  // Calcular estadísticas de décadas
  final decadeCounts = <String, List<Movie>>{};
  
  for (final movie in favoriteMovies) {
    final year = movie.releaseDate.year;
    String decade;
    
    if (year >= 1980 && year < 1990) {
      decade = '1980s';
    } else if (year >= 1990 && year < 2000) {
      decade = '1990s';
    } else if (year >= 2000 && year < 2010) {
      decade = '2000s';
    } else if (year >= 2010 && year < 2020) {
      decade = '2010s';
    } else if (year >= 2020) {
      decade = '2020s';
    } else {
      decade = 'Before 1980';
    }
    
    decadeCounts.putIfAbsent(decade, () => []).add(movie);
  }

  final decadeStatsList = ['1980s', '1990s', '2000s', '2010s', '2020s', 'Before 1980']
      .map((decade) {
    final movies = decadeCounts[decade] ?? [];
    final avgRating = movies.isEmpty
        ? 0.0
        : movies.map((m) => m.voteAverage).reduce((a, b) => a + b) / movies.length;
    
    return DecadeStats(
      decade: decade,
      count: movies.length,
      averageRating: avgRating,
    );
  }).where((stat) => stat.count > 0).toList(); // Solo mostrar décadas con películas

  // Calcular distribución de ratings
  final ratingRanges = {
    '0-2': 0,
    '2-4': 0,
    '4-6': 0,
    '6-8': 0,
    '8-10': 0,
  };

  for (final movie in favoriteMovies) {
    final rating = movie.voteAverage;
    if (rating < 2) {
      ratingRanges['0-2'] = ratingRanges['0-2']! + 1;
    } else if (rating < 4) {
      ratingRanges['2-4'] = ratingRanges['2-4']! + 1;
    } else if (rating < 6) {
      ratingRanges['4-6'] = ratingRanges['4-6']! + 1;
    } else if (rating < 8) {
      ratingRanges['6-8'] = ratingRanges['6-8']! + 1;
    } else {
      ratingRanges['8-10'] = ratingRanges['8-10']! + 1;
    }
  }

  final ratingDistributionList = ratingRanges.entries
      .where((entry) => entry.value > 0) // Solo mostrar rangos con películas
      .map((entry) {
    return RaitingDistribution(
      range: entry.key,
      count: entry.value,
    );
  }).toList();

  // Calcular promedio general
  final overallAvg = favoriteMovies.isEmpty
      ? 0.0
      : favoriteMovies.map((m) => m.voteAverage).reduce((a, b) => a + b) / favoriteMovies.length;

  return StatsState(
    genreStats: top5Genres,
    decadeStats: decadeStatsList,
    ratingDistribution: ratingDistributionList,
    totalMovies: favoriteMovies.length,
    overallAverageRating: overallAvg,
    isLoading: false,
    isEmpty: false,
  );
});