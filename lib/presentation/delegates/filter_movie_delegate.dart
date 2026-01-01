import 'package:cinemapedia_app/domain/entities/movie.dart';
import 'package:cinemapedia_app/presentation/providers/providers.dart';
import 'package:cinemapedia_app/presentation/widgets/widgets.dart';
import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef FilterMoviesCallback = Future<void> Function({
  int? genreId,
  int? year,
  double? minRating,
  String? language,
});

class FilterMovieDelegate extends SearchDelegate<Movie?> {
  final FilterMoviesCallback filterMovies;
  final WidgetRef ref;
  
  int? selectedGenre;
  int? selectedYear;
  double? selectedRating;
  String? selectedLanguage;
  
  final List<int> genres = [
    28, // Action
    18, // Drama
    35, // Comedy
    16, // Animation
    27, // Horror
    10749, // Romance
    878, // Sci-Fi
    53, // Thriller
  ];
  
  final List<String> genreNames = [
    'Action',
    'Drama',
    'Comedy',
    'Animation',
    'Horror',
    'Romance',
    'Sci-Fi',
    'Thriller',
  ];
  
  final List<String> languages = ['en', 'es', 'fr', 'de', 'it', 'ja', 'ko', 'zh'];
  final List<String> languageNames = [
    'English',
    'Spanish',
    'French',
    'German',
    'Italian',
    'Japanese',
    'Korean',
    'Chinese',
  ];

  FilterMovieDelegate({
    required this.filterMovies,
    required this.ref,
  });

  @override
  String? get searchFieldLabel => 'Filter movies';

  @override
  List<Widget>? buildActions(BuildContext context) {
    final hasFilters = selectedGenre != null || selectedYear != null || 
                      selectedRating != null || selectedLanguage != null;
    
    return [
      if (hasFilters)
        FadeIn(
          child: IconButton(
            onPressed: () {
              selectedGenre = null;
              selectedYear = null;
              selectedRating = null;
              selectedLanguage = null;
              ref.read(filteredMoviesProvider.notifier).searchWithFilters(
                genreId: null,
                year: null,
                minRating: null,
                language: null,
              );
            },
            icon: const Icon(Icons.clear_rounded),
            tooltip: 'Clear filters',
          ),
        ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      onPressed: () => close(context, null),
      icon: const Icon(Icons.arrow_back_ios_new_rounded),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    final filteredState = ref.watch(filteredMoviesProvider);
    
    if (filteredState.isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }
    
    if (filteredState.movies.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.movie_filter_outlined,
              size: 80,
              color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'No movies found',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Try adjusting your filters',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }
    
    return Padding(
      padding: const EdgeInsets.all(8),
      child: MoviesMasonry(
        movies: filteredState.movies,
        loadNextPage: () async {
          await ref.read(filteredMoviesProvider.notifier).loadNextPage();
          return ref.read(filteredMoviesProvider).movies;
        },
      ),
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final filteredState = ref.watch(filteredMoviesProvider);
    
    return StatefulBuilder(
      builder: (context, setState) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Icon(Icons.tune_rounded, color: colors.primary, size: 28),
                  const SizedBox(width: 12),
                  Text(
                    'Advanced Filters',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              
              // Filtro de género
              _FilterSection(
                title: 'Genre',
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (int i = 0; i < genres.length; i++)
                      FilterChip(
                        label: Text(genreNames[i]),
                        selected: selectedGenre == genres[i],
                        onSelected: (selected) {
                          setState(() {
                            selectedGenre = selected ? genres[i] : null;
                          });
                        },
                        selectedColor: colors.primaryContainer,
                        checkmarkColor: colors.onPrimaryContainer,
                      ),
                  ],
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Filtro de año
              _FilterSection(
                title: 'Year',
                child: SizedBox(
                  height: 50,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: 50,
                    itemBuilder: (context, index) {
                      final year = DateTime.now().year - index;
                      final isSelected = selectedYear == year;
                      
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(year.toString()),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              selectedYear = selected ? year : null;
                            });
                          },
                          selectedColor: colors.primaryContainer,
                          labelStyle: TextStyle(
                            color: isSelected 
                                ? colors.onPrimaryContainer 
                                : colors.onSurface,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Filtro de rating
              _FilterSection(
                title: 'Minimum Rating',
                child: Wrap(
                  spacing: 8,
                  children: [
                    for (final rating in [7.0, 7.5, 8.0, 8.5, 9.0])
                      FilterChip(
                        label: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.star_rounded, size: 16),
                            const SizedBox(width: 4),
                            Text(rating.toStringAsFixed(1)),
                          ],
                        ),
                        selected: selectedRating == rating,
                        onSelected: (selected) {
                          setState(() {
                            selectedRating = selected ? rating : null;
                          });
                        },
                        selectedColor: colors.primaryContainer,
                        checkmarkColor: colors.onPrimaryContainer,
                      ),
                  ],
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Filtro de idioma
              _FilterSection(
                title: 'Language',
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (int i = 0; i < languages.length; i++)
                      FilterChip(
                        label: Text(languageNames[i]),
                        selected: selectedLanguage == languages[i],
                        onSelected: (selected) {
                          setState(() {
                            selectedLanguage = selected ? languages[i] : null;
                          });
                        },
                        selectedColor: colors.primaryContainer,
                        checkmarkColor: colors.onPrimaryContainer,
                      ),
                  ],
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Botón de búsqueda
              FilledButton.icon(
                onPressed: filteredState.isLoading ? null : () async {
                  await filterMovies(
                    genreId: selectedGenre,
                    year: selectedYear,
                    minRating: selectedRating,
                    language: selectedLanguage,
                  );
                  // Esperar un poco para que el estado se actualice
                  await Future.delayed(const Duration(milliseconds: 100));
                  showResults(context);
                },
                icon: filteredState.isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Icon(Icons.search_rounded),
                label: Text(filteredState.isLoading ? 'Searching...' : 'Apply Filters'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  minimumSize: const Size(double.infinity, 50),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FilterSection extends StatelessWidget {
  final String title;
  final Widget child;

  const _FilterSection({
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        child,
      ],
    );
  }
}

