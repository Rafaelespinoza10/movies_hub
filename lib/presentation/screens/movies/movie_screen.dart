import 'package:cinemapedia_app/domain/entities/cast.dart';
import 'package:cinemapedia_app/domain/entities/movie.dart';
import 'package:cinemapedia_app/presentation/providers/providers.dart';
import 'package:cinemapedia_app/presentation/providers/storage/favorite_movies_provider.dart';
import 'package:cinemapedia_app/presentation/shared/colors_neon.dart';
import 'package:cinemapedia_app/config/helpers/human_formats.dart';
import 'package:cinemapedia_app/presentation/widgets/movies/movie_horizontal_listview.dart';
import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

class MovieScreen extends ConsumerStatefulWidget {
  static String name = 'movie_screen';
  final String movieId;

  const MovieScreen({super.key, required this.movieId});

  @override
  ConsumerState<MovieScreen> createState() => _MovieScreenState();
}

class _MovieScreenState extends ConsumerState<MovieScreen> {
  @override
  void initState() {
    super.initState();
    ref.read(movieInformationProvider.notifier).loadMovie(widget.movieId);
    ref.read(actorsMovieProvider.notifier).loadActors(widget.movieId);
  }

  @override
  Widget build(BuildContext context) {
    final Movie? movie = ref.watch(movieInformationProvider)[widget.movieId];
    
    if (movie == null) {
      return Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        body: const Center(
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: CustomScrollView(
        physics: const ClampingScrollPhysics(),
        slivers: [
          _CustomSliverAppBar(movie: movie),
          SliverToBoxAdapter(
            child: _MovieDetails(movie: movie),
          ),
        ],
      ),
    );
  }
}

class _CustomSliverAppBar extends ConsumerWidget {
  final Movie movie;  
  const _CustomSliverAppBar({required this.movie});

  @override
  Widget build(BuildContext context, ref) {
    final size = MediaQuery.of(context).size;
    final colors = Theme.of(context).colorScheme;
    final neonColor = ColorsNeon.neonColors[movie.id % ColorsNeon.neonColors.length];
    
    final isFavoriteFuture =  ref.watch(isFavoriteMovieProvider(movie.id));
    final isFavorite = isFavoriteFuture.valueOrNull ?? false;

    
    // Función helper para obtener imagen de alta calidad
    String getHighQualityImage(String imagePath) {
      if (imagePath.isEmpty || !imagePath.contains('image.tmdb.org')) {
        return imagePath;
      }
      // Reemplazar w500 por w1280 para mejor calidad en backdrop
      return imagePath.replaceAll('/w500', '/w1920');
    }
    
    return SliverAppBar(
      actions: [
        
        Container(
          margin: const EdgeInsets.only(right: 8, top: 8),
          decoration: BoxDecoration(
            color: isFavorite ? Colors.black.withOpacity(0.6) : Colors.black.withOpacity(0.3),
            shape: BoxShape.circle,
            border: Border.all(
              color: isFavorite ? Colors.redAccent : Colors.redAccent.withOpacity(0.5),
              width: isFavorite ? 2.5 : 2,
            ),
            boxShadow: [
              BoxShadow(
                color: isFavorite ? Colors.redAccent.withOpacity(0.8) : Colors.redAccent.withOpacity(0.6),
              blurRadius: isFavorite ? 20 : 15,
              spreadRadius: isFavorite ? 4 : 3,
              offset: const Offset(0, 4),
              ),
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 10,
                spreadRadius: 1,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () async{
                await 
                ref.read(favoriteMoviesProvider.notifier).toggleFavoriteMovie(movie);
                ref.invalidate(isFavoriteMovieProvider(movie.id));
              },
              borderRadius: BorderRadius.circular(30),
              child: Container(
                padding: const EdgeInsets.all(8),
                child: Icon(
                  isFavoriteFuture.when(
                    data: (isFavorite) => isFavorite ? Icons.favorite_rounded : Icons.favorite_outline_rounded,
                    error: (error, stackTrace) => Icons.favorite_outline_rounded,
                    loading: () => Icons.favorite_outline_rounded,
                  ),
                size: 28,
                color: Colors.redAccent,
                ),
              ),
            ),
          ),
        ),
      ],
      expandedHeight: size.height * 0.5,
      pinned: true,
      backgroundColor: Colors.black,
      foregroundColor: Colors.white,
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.only(left: 20, bottom: 16, right: 20),
        centerTitle: false,
        background: Stack(
          fit: StackFit.expand,
          children: [
            Container(
              color: Colors.black,
            ),
            // Imagen de fondo con alta calidad - mostrando toda la imagen
            Align(
              alignment: Alignment.topCenter,
              child: Image.network(
                getHighQualityImage(
                  movie.backdropPath.isNotEmpty ? movie.backdropPath : movie.posterPath,
                ),
                fit: BoxFit.cover,
                width: double.infinity,
                height: size.height ,
                filterQuality: FilterQuality.high,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: colors.surfaceContainerHighest,
                    child: Icon(
                      Icons.image_not_supported,
                      color: colors.onSurfaceVariant,
                      size: 64,
                    ),
                  );
                },
              ),
            ),
            // Degradado principal tipo YouTube (más sutil para ver mejor la imagen)
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withOpacity(0.3),
                      Colors.black.withOpacity(0.1),
                      Colors.transparent,
                      Colors.black.withOpacity(0.2),
                      Colors.black.withOpacity(0.6),
                    ],
                    stops: const [0.0, 0.25, 0.45, 0.65, 1.0],
                  ),
                ),
              ),
            ),
            // Degradado lateral con color neón (más sutil)
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      neonColor.withOpacity(0.08),
                      Colors.transparent,
                      Colors.transparent,
                      neonColor.withOpacity(0.1),
                    ],
                    stops: const [0.0, 0.3, 0.7, 1.0],
                  ),
                ),
              ),
            ),
            // Información sobre la imagen
            Positioned(
              left: 20,
              right: 20,
              bottom: 100,
              child: FadeInUp(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Badges de rating y año
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        _InfoBadge(
                          icon: Icons.star_rounded,
                          text: movie.voteAverage.toStringAsFixed(1),
                          color: Colors.amber,
                        ),
                        _InfoBadge(
                          icon: Icons.calendar_today_rounded,
                          text: movie.releaseDate.year.toString(),
                          color: neonColor,
                        ),
                        if (movie.originalLanguage != movie.originalTitle)
                          _InfoBadge(
                            icon: Icons.language_rounded,
                            text: movie.originalLanguage.toUpperCase(),
                            color: colors.primary,
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Título grande
                    Text(
                      movie.title,
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 0.5,
                        shadows: [
                          Shadow(
                            color: Colors.black87,
                            blurRadius: 20,
                          ),
                        ],
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (movie.originalTitle != movie.title) ...[
                      const SizedBox(height: 8),
                      Text(
                        movie.originalTitle,
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white.withOpacity(0.8),
                          fontStyle: FontStyle.italic,
                          shadows: const [
                            Shadow(
                              color: Colors.black87,
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoBadge extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const _InfoBadge({
    required this.icon,
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.25),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(
          color: color.withOpacity(0.6),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.2),
            blurRadius: 8,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _MovieDetails extends StatelessWidget {
  final Movie movie;
  const _MovieDetails({required this.movie});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final neonColor = ColorsNeon.neonColors[movie.id % ColorsNeon.neonColors.length];
    
    return FadeInUp(
      delay: const Duration(milliseconds: 200),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Stats Cards mejoradas
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    icon: Icons.star_rounded,
                    label: 'Rating',
                    value: movie.voteAverage.toStringAsFixed(1),
                    color: Colors.amber,
                    neonColor: neonColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    icon: Icons.people_rounded,
                    label: 'Votes',
                    value: HumanFormats.humanReadableNumber(movie.voteCount.toDouble()),
                    color: neonColor,
                    neonColor: neonColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    icon: Icons.trending_up_rounded,
                    label: 'Popularity',
                    value: HumanFormats.humanReadableNumber(movie.popularity),
                    color: colors.primary,
                    neonColor: neonColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            
            // Overview con diseño mejorado
            if (movie.overview.isNotEmpty) ...[
              Row(
                children: [
                  Container(
                    width: 4,
                    height: 24,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          neonColor,
                          neonColor.withOpacity(0.5),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Overview',
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Poster a la izquierda
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      width: 120,
                      height: 180,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: neonColor.withOpacity(0.3),
                            blurRadius: 12,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: movie.posterPath != 'no-poster'
                          ? Image.network(
                              movie.posterPath,
                              fit: BoxFit.cover,
                              loadingBuilder: (context, child, loadingProgress) {
                                if (loadingProgress == null) return child;
                                return Container(
                                  color: colors.surfaceContainerHighest,
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      value: loadingProgress.expectedTotalBytes != null
                                          ? loadingProgress.cumulativeBytesLoaded /
                                              loadingProgress.expectedTotalBytes!
                                          : null,
                                    ),
                                  ),
                                );
                              },
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: colors.surfaceContainerHighest,
                                  child: Icon(
                                    Icons.movie_rounded,
                                    color: colors.onSurfaceVariant,
                                    size: 40,
                                  ),
                                );
                              },
                            )
                          : Container(
                              color: colors.surfaceContainerHighest,
                              child: Icon(
                                Icons.movie_rounded,
                                color: colors.onSurfaceVariant,
                                size: 40,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Contenido del Overview
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerHighest.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: neonColor.withOpacity(0.15),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        movie.overview,
                        style: textTheme.bodyLarge?.copyWith(
                          height: 1.7,
                          color: colors.onSurfaceVariant,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
            ],
            
            // Información adicional en cards
            Row(
              children: [
                Expanded(
                  child: _InfoCard(
                    icon: Icons.calendar_today_rounded,
                    title: 'Release Date',
                    value: DateFormat('MMMM d, yyyy').format(movie.releaseDate),
                    neonColor: neonColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _InfoCard(
                    icon: Icons.language_rounded,
                    title: 'Language',
                    value: movie.originalLanguage.toUpperCase(),
                    neonColor: neonColor,
                  ),
                ),
                if (movie.video) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: _InfoCard(
                      icon: Icons.play_circle_rounded,
                      title: 'Available',
                      value: 'Video Available',
                      neonColor: neonColor,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 28),
            
            // Géneros
            if (movie.genreIds.isNotEmpty) ...[
              Row(
                children: [
                  Container(
                    width: 4,
                    height: 24,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          neonColor,
                          neonColor.withOpacity(0.5),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Genres',
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: movie.genreIds.map((genre) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHighest.withOpacity(0.6),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: neonColor.withOpacity(0.3),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: neonColor.withOpacity(0.2),
                          blurRadius: 8,
                          spreadRadius: 0,
                        ),
                      ],
                    ),
                    child: Text(
                      genre,
                      style: textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: neonColor,
                        letterSpacing: 0.5,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 28),
              
              // Trailer Section
              _TrailerSection(movieId: movie.id.toString(), neonColor: neonColor),
              const SizedBox(height: 28),
              
              // Actors Section
              Row(
                children: [
                  Container(
                    width: 4,
                    height: 24,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          neonColor,
                          neonColor.withOpacity(0.5),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Actors',
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _ActorByMovie(movieId: movie.id),
              const SizedBox(height: 28),
              
              // Similar Movies Section
              _SimilarMoviesSection(movieId: movie.id.toString(), neonColor: neonColor),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final Color neonColor;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.neonColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color.withOpacity(0.15),
            color.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withOpacity(0.4),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 18,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 12,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color neonColor;

  const _InfoCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.neonColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withOpacity(0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: neonColor.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: neonColor, size: 20),
          const SizedBox(height: 8),
          Text(
            title,
            style: textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActorByMovie extends ConsumerWidget {
  final int movieId;
  const _ActorByMovie({required this.movieId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
  final colors = Theme.of(context).colorScheme;
  final textTheme = Theme.of(context).textTheme;
  final List<Actor> actorsByMovie = ref.watch(actorsMovieProvider)[movieId.toString()] ?? [];
  if (actorsByMovie.isEmpty) {
    return Center(
      child: CircularProgressIndicator(strokeWidth: 2),
    );
  }
    return  SizedBox(
      height: 300,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: actorsByMovie.length,
        itemBuilder: (context, index){
          final actor = actorsByMovie[index];
          return Container(
            padding: const EdgeInsets.all(8),
            width: 150,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: actor.profilePath.isNotEmpty
                      ? Image.network(
                          actor.profilePath,
                          height: 180,
                          width: 150,
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Container(
                              height: 180,
                              width: 150,
                              color: colors.surfaceContainerHighest,
                              child: Center(
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  value: loadingProgress.expectedTotalBytes != null
                                      ? loadingProgress.cumulativeBytesLoaded /
                                          loadingProgress.expectedTotalBytes!
                                      : null,
                                ),
                              ),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) {
                            return _ActorPlaceholder(
                              height: 180,
                              width: 150,
                              colors: colors,
                            );
                          },
                        )
                      : _ActorPlaceholder(
                          height: 180,
                          width: 150,
                          colors: colors,
                        ),
                ),
                SizedBox(height: 8),
                Text(actor.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w500),),
                Text('as ${actor.character}', maxLines: 1, overflow: TextOverflow.ellipsis, style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500),)
              ]
            )
          );
        }
      )
    );
  }
}

class _ActorPlaceholder extends StatelessWidget {
  final double height;
  final double width;
  final ColorScheme colors;

  const _ActorPlaceholder({
    required this.height,
    required this.width,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Icon(
        Icons.person_rounded,
        size: 60,
        color: colors.onSurfaceVariant.withOpacity(0.5),
      ),
    );
  }
}

class _TrailerSection extends ConsumerWidget {
  final String movieId;
  final Color neonColor;

  const _TrailerSection({
    required this.movieId,
    required this.neonColor,
  });

  Future<void> _launchYouTube(BuildContext context, String videoKey) async {
    try {
      // URL de YouTube para web (funciona en iOS y Android)
      final youtubeWebUrl = Uri.parse('https://www.youtube.com/watch?v=$videoKey');
      
      // Intentar abrir directamente sin verificar primero (evita el error de channel en iOS)
      try {
        await launchUrl(
          youtubeWebUrl,
          mode: LaunchMode.externalApplication,
        );
      } catch (e) {
        // Si falla con externalApplication, intentar con platformDefault
        try {
          await launchUrl(
            youtubeWebUrl,
            mode: LaunchMode.platformDefault,
          );
        } catch (e2) {
          // Si ambos fallan, mostrar error
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('No se pudo abrir el trailer. Error: ${e2.toString()}'),
                backgroundColor: Colors.redAccent,
                duration: const Duration(seconds: 3),
              ),
            );
          }
        }
      }
    } catch (e) {
      // Si falla completamente, mostrar un snackbar con el error
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al abrir el trailer: ${e.toString()}'),
            backgroundColor: Colors.redAccent,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final videosAsync = ref.watch(movieVideosProvider(movieId));

    return videosAsync.when(
      data: (videos) {
        if (videos.isEmpty) {
          return const SizedBox.shrink();
        }
        
        // Tomar el primer trailer oficial, o el primero disponible
        final trailer = videos.firstWhere(
          (v) => v.official && v.type.toLowerCase() == 'trailer',
          orElse: () => videos.first,
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 4,
                  height: 24,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        neonColor,
                        neonColor.withOpacity(0.5),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Trailer',
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            FadeInUp(
              delay: const Duration(milliseconds: 100),
              child: GestureDetector(
                onTap: () => _launchYouTube(context, trailer.key),
                child: Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: neonColor.withOpacity(0.3),
                        blurRadius: 15,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.network(
                          'https://img.youtube.com/vi/${trailer.key}/maxresdefault.jpg',
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: Theme.of(context).colorScheme.surfaceContainerHighest,
                              child: Icon(
                                Icons.play_circle_outline,
                                size: 60,
                                color: neonColor,
                              ),
                            );
                          },
                        ),
                      ),
                      // Overlay con gradiente
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withOpacity(0.6),
                            ],
                          ),
                        ),
                      ),
                      // Botón de play centrado
                      Center(
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.redAccent.withOpacity(0.9),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.redAccent.withOpacity(0.5),
                                blurRadius: 20,
                                spreadRadius: 5,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.play_arrow_rounded,
                            color: Colors.white,
                            size: 48,
                          ),
                        ),
                      ),
                      // Nombre del trailer en la parte inferior
                      Positioned(
                        left: 16,
                        right: 16,
                        bottom: 16,
                        child: Text(
                          trailer.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            shadows: [
                              Shadow(
                                color: Colors.black87,
                                blurRadius: 10,
                              ),
                            ],
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
      loading: () => const SizedBox(
        height: 200,
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      ),
      error: (error, stackTrace) => const SizedBox.shrink(),
    );
  }
}

class _SimilarMoviesSection extends ConsumerWidget {
  final String movieId;
  final Color neonColor;

  const _SimilarMoviesSection({
    required this.movieId,
    required this.neonColor,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final similarMoviesAsync = ref.watch(similarMoviesProvider(movieId));

    return similarMoviesAsync.when(
      data: (movies) {
        if (movies.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 4,
                  height: 24,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        neonColor,
                        neonColor.withOpacity(0.5),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Similar Movies',
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            MovieHorizontalListView(
              movies: movies,
            ),
          ],
        );
      },
      loading: () => const SizedBox(
        height: 200,
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      ),
      error: (error, stackTrace) => const SizedBox.shrink(),
    );
  }
}