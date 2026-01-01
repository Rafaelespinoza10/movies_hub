import 'package:animate_do/animate_do.dart';
import 'package:card_swiper/card_swiper.dart';
import 'package:cinemapedia_app/domain/entities/movie.dart';
import 'package:cinemapedia_app/presentation/shared/colors_neon.dart';
import 'package:flutter/material.dart';

class MoviesSlideshow extends StatelessWidget {
  final List<Movie> movies;

  const MoviesSlideshow({super.key, required this.movies});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 30),
      child: SizedBox(
        height: 280,
        width: double.infinity,
        child: Swiper(
          viewportFraction: 0.8,
          scale: 0.9,
          autoplay: true,
          pagination: SwiperPagination(
            margin: const EdgeInsets.only(top: 0),
            builder: DotSwiperPaginationBuilder(
              activeColor: Colors.purpleAccent,
              color: colors.onSurface.withOpacity(0.2),
              activeSize: 8,
              size: 5,
            ),
          ),
          itemCount: movies.length,
          itemBuilder: (context, index) {
            final movie = movies[index];
            return _Slide(movie: movie, index: index);
          },
        ),
      ),
    );
  }
}

class _Slide extends StatelessWidget {
  final Movie movie;
  final int index;
  const _Slide({required this.movie, required this.index});

  Color get neonColor => ColorsNeon.neonColors[index % ColorsNeon.neonColors.length];

  @override
  Widget build(BuildContext context) {
   
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 30),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            // Sombra base oscura
            BoxShadow(
              color: Colors.black.withOpacity(0.4),
              blurRadius: 15,
              offset: const Offset(0, 8),
              spreadRadius: 0,
            ),
            // Glow neon colorido
            BoxShadow(
              color: neonColor.withOpacity(0.6),
              blurRadius: 25,
              offset: const Offset(0, 0),
              spreadRadius: 2,
            ),
            BoxShadow(
              color: neonColor.withOpacity(0.4),
              blurRadius: 40,
              offset: const Offset(0, 0),
              spreadRadius: 5,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Imagen de fondo
              Image.network(
                movie.backdropPath,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress != null) {
                    return DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.grey.shade900,
                            Colors.grey.shade800,
                          ],
                        ),
                      ),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: neonColor,
                          strokeWidth: 3,
                        ),
                      ),
                    );
                  }
                  return FadeIn(child: child);
                },
                errorBuilder: (context, error, stackTrace) {
                  return DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.grey.shade900,
                          Colors.grey.shade800,
                        ],
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        Icons.image_not_supported_outlined,
                        color: Colors.grey.shade600,
                        size: 48,
                      ),
                    ),
                  );
                },
              ),
              
              // Borde neon sutil en el interior
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: neonColor.withOpacity(0.3),
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
  }
}