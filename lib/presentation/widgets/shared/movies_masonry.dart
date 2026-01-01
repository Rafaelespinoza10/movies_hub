import 'package:cinemapedia_app/domain/entities/movie.dart';
import 'package:cinemapedia_app/presentation/widgets/widgets.dart';
import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';

class MoviesMasonry extends StatefulWidget {
  final List<Movie> movies;
  final Future<List<Movie>> Function()? loadNextPage;

  const MoviesMasonry({super.key, required this.movies, this.loadNextPage});

  @override
  State<MoviesMasonry> createState() => _MoviesMasonryState();
}

class _MoviesMasonryState extends State<MoviesMasonry> {
  bool isLastPage = false;
  bool isLoading = false;
  final ScrollController scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    scrollController.addListener(_scrollListener);
  }
  
  void _scrollListener() {
    if (widget.loadNextPage == null) return;
    if (isLoading || isLastPage) return;
    
    if (!scrollController.hasClients) return;
    
    final position = scrollController.position;
    if (!position.hasContentDimensions) return;
    if (position.maxScrollExtent <= 0) return;
    
    if ((position.pixels + 200) >= position.maxScrollExtent) {
      loadNextMoviesPage();
    }
  }
  
  
  @override
  void dispose() {
    scrollController.removeListener(_scrollListener);
    scrollController.dispose();
    super.dispose();
  }

  Future<void> loadNextMoviesPage() async {
    if (isLoading || isLastPage) return;
    if (widget.loadNextPage == null) return;

    setState(() {
      isLoading = true;
    });
    
    try {
      final newMovies = await widget.loadNextPage!();
      
      if (mounted) {
        setState(() {
          isLoading = false;
          if (newMovies.isEmpty) {
            isLastPage = true;
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    
    if (widget.movies.isEmpty && !isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FadeIn(
              child: Icon(
                Icons.movie_filter_outlined,
                size: 80,
                color: colors.onSurfaceVariant.withOpacity(0.5),
              ),
            ),
            const SizedBox(height: 16),
            FadeInUp(
              delay: const Duration(milliseconds: 100),
              child: Text(
                'You have no favorite movies. Add some to your favorites list.',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final crossAxisCount = MediaQuery.of(context).size.width < 600 ? 2 : 3;
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: MasonryGridView.count(
        controller: scrollController,
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        itemCount: widget.movies.length + (isLoading ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == widget.movies.length) {
            return FadeInUp(
              child: Container(
                padding: const EdgeInsets.all(40),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: colors.primary,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Cargando más...',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ) ?? const TextStyle(),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          final movie = widget.movies[index];
          
          // Efecto escalonado con animación
          return FadeInUp(
            delay: Duration(milliseconds: (index % 6) * 2),
            child: _PinterestMovieCard(
              movie: movie,
              index: index,
            ),
          );
        },
      ),
    );
  }
}

class _PinterestMovieCard extends StatelessWidget {
  final Movie movie;
  final int index;

  const _PinterestMovieCard({
    required this.movie,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    // Crear aspect ratios variables tipo Pinterest basadas en el índice
    final heightVariation = index % 4;
    double aspectRatio = 0.67; // Aspect ratio típico de poster (2:3 = 0.67)
    
    switch (heightVariation) {
      case 0:
        aspectRatio = 0.30; // Altura normal (2:3)
        break;
      case 1:
        aspectRatio = 0.55; // Más alto (más estrecho)
        break;
      case 2:
        aspectRatio = 0.75; // Más bajo (más ancho)
        break;
      case 3:
        aspectRatio = 0.60; // Medio-alto
        break;
    }
    
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          // Sombra suave tipo Pinterest
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            spreadRadius: 0,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              // La navegación se maneja en MoviePosterLink
            },
            borderRadius: BorderRadius.circular(16),
            child: AspectRatio(
              aspectRatio: aspectRatio,
              child: MoviePosterLink(movie: movie),
            ),
          ),
        ),
      ),
    );
  }
}