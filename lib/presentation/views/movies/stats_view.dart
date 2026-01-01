import 'package:cinemapedia_app/domain/entities/stats.dart';
import 'package:cinemapedia_app/presentation/providers/providers.dart';
import 'package:cinemapedia_app/presentation/providers/storage/favorite_movies_provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:animate_do/animate_do.dart';

class StatsView extends ConsumerWidget {
  const StatsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(statsProvider);

    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      body: statsAsync.when(
        data: (stats) {
          // Si no hay favoritas, mostrar mensaje
          if (stats.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.favorite_border_rounded,
                    size: 80,
                    color: colors.onSurfaceVariant.withOpacity(0.5),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No Favorite Movies',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: Text(
                      'Add movies to your favorites to see statistics',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            );
          }

          // Si hay favoritas, mostrar estadísticas
          return CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                expandedHeight: 120,
                flexibleSpace: FlexibleSpaceBar(
                  title: const Text(
                    'My Statistics',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  centerTitle: true,
                ),
                actions: [
                  // Botón temporal para limpiar favoritos
                  IconButton(
                    icon: const Icon(Icons.delete_outline_rounded),
                    tooltip: 'Clear all favorites',
                    onPressed: () async {
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Clear All Favorites'),
                          content: const Text(
                            'Are you sure you want to delete all your favorite movies? This action cannot be undone.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('Cancel'),
                            ),
                            FilledButton(
                              onPressed: () => Navigator.pop(context, true),
                              child: const Text('Delete All'),
                            ),
                          ],
                        ),
                      );

                      if (confirmed == true) {
                        final localStorageRepository = ref.read(localStorageRepositoryProvider);
                        await localStorageRepository.clearAllFavorites();
                        // Invalidar el provider para refrescar
                        ref.invalidate(favoriteMoviesProvider);
                        ref.invalidate(statsProvider);
                        
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('All favorites have been deleted'),
                            ),
                          );
                        }
                      }
                    },
                  ),
                ],
              ),
              SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // Resumen general
                    FadeInDown(
                      child: _SummaryCard(
                        totalMovies: stats.totalMovies,
                        averageRating: stats.overallAverageRating,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Gráfico de géneros
                    FadeInLeft(
                      delay: const Duration(milliseconds: 100),
                      child: _GenreChart(genreStats: stats.genreStats),
                    ),
                    const SizedBox(height: 24),

                    // Gráfico de décadas
                    FadeInRight(
                      delay: const Duration(milliseconds: 200),
                      child: _DecadeChart(decadeStats: stats.decadeStats),
                    ),
                    const SizedBox(height: 24),

                    // Distribución de ratings
                    FadeInUp(
                      delay: const Duration(milliseconds: 300),
                      child: _RatingDistributionChart(
                        ratingDistribution: stats.ratingDistribution,
                      ),
                    ),
                  ]),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Text('Error: $error'),
        ),
      ),
    );
  }
}

// Card de resumen
class _SummaryCard extends StatelessWidget {
  final int totalMovies;
  final double averageRating;

  const _SummaryCard({
    required this.totalMovies,
    required this.averageRating,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colors.outline.withOpacity(0.2),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _StatItem(
            icon: Icons.movie_outlined,
            label: 'Total Movies',
            value: totalMovies.toString(),
            color: colors.primary,
          ),
          Container(
            width: 1,
            height: 60,
            color: colors.outline.withOpacity(0.2),
          ),
          _StatItem(
            icon: Icons.star_rounded,
            label: 'Avg Rating',
            value: averageRating.toStringAsFixed(1),
            color: Colors.amber,
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        Icon(icon, color: color, size: 32),
        const SizedBox(height: 8),
        Text(
          value,
          style: textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

// Gráfico de géneros (Pie Chart - Top 5)
class _GenreChart extends StatelessWidget {
  final List<GenreStats> genreStats;

  const _GenreChart({required this.genreStats});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final total = genreStats.fold<int>(
      0,
      (sum, item) => sum + item.count,
    );

    return _ChartCard(
      title: 'Top 5 Genres',
      icon: Icons.category_rounded,
      child: Column(
        children: [
          SizedBox(
            height: 200,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 40,
                sections: genreStats.asMap().entries.map((entry) {
                  final index = entry.key;
                  final stat = entry.value;
                  final percentage = total > 0 ? (stat.count / total) * 100 : 0.0;
                  
                  return PieChartSectionData(
                    value: stat.count.toDouble(),
                    title: '${percentage.toStringAsFixed(1)}%',
                    color: _getColorForIndex(index),
                    radius: 70,
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Leyenda abajo del gráfico
          Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: genreStats.asMap().entries.map((entry) {
              final index = entry.key;
              final stat = entry.value;
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: _getColorForIndex(index),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${stat.name} (${stat.count})',
                    style: TextStyle(
                      fontSize: 11,
                      color: colors.onSurface,
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Color _getColorForIndex(int index) {
    final colors = [
      Colors.blue,
      Colors.purple,
      Colors.orange,
      Colors.green,
      Colors.red,
    ];
    return colors[index % colors.length];
  }
}

// Gráfico de décadas (Barras Horizontales)
class _DecadeChart extends StatelessWidget {
  final List<DecadeStats> decadeStats;

  const _DecadeChart({required this.decadeStats});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final maxCount = decadeStats.isEmpty
        ? 1
        : decadeStats.map((d) => d.count).reduce((a, b) => a > b ? a : b);

    return _ChartCard(
      title: 'Movies by Decade',
      icon: Icons.history_rounded,
      child: Column(
        children: [
          SizedBox(
            height: 180,
            child: BarChart(
          BarChartData(
            alignment: BarChartAlignment.spaceBetween,
            maxY: maxCount.toDouble(),
            barTouchData: BarTouchData(
              enabled: true,
              touchTooltipData: BarTouchTooltipData(
                getTooltipColor: (group) => colors.primaryContainer,
                getTooltipItem: (group, groupIndex, rod, rodIndex) {
                  final decade = decadeStats[groupIndex];
                  return BarTooltipItem(
                    '${decade.decade}\n${decade.count} movies',
                    const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  );
                },
              ),
            ),
            titlesData: FlTitlesData(
              show: true,
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 50,
                  getTitlesWidget: (value, meta) {
                    if (value.toInt() >= 0 && value.toInt() < decadeStats.length) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          decadeStats[value.toInt()].decade,
                          style: const TextStyle(fontSize: 11),
                        ),
                      );
                    }
                    return const Text('');
                  },
                ),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 50,
                  getTitlesWidget: (value, meta) {
                    return Text(
                      value.toInt().toString(),
                      style: const TextStyle(fontSize: 11),
                    );
                  },
                ),
              ),
            ),
            borderData: FlBorderData(show: false),
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: maxCount > 0 ? (maxCount / 5).ceilToDouble() : 1,
            ),
            barGroups: decadeStats.asMap().entries.map((entry) {
              final index = entry.key;
              final stat = entry.value;
              return BarChartGroupData(
                x: index,
                barRods: [
                  BarChartRodData(
                    toY: stat.count.toDouble(),
                    color: colors.primary,
                    width: 25,
                    borderRadius: const BorderRadius.horizontal(
                      right: Radius.circular(4),
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
            ),
          ),
          const SizedBox(height: 22),
          // Leyenda abajo del gráfico
          Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: decadeStats.map((stat) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: colors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '${stat.decade}: ${stat.count}',
                    style: TextStyle(
                      fontSize: 11,
                      color: colors.onSurface,
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

// Distribución de ratings (Pie Chart)
class _RatingDistributionChart extends StatelessWidget {
  final List<RaitingDistribution> ratingDistribution;

  const _RatingDistributionChart({required this.ratingDistribution});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final total = ratingDistribution.fold<int>(
      0,
      (sum, item) => sum + item.count,
    );

    return _ChartCard(
      title: 'Rating Distribution',
      icon: Icons.pie_chart_rounded,
      child: Column(
        children: [
          SizedBox(
            height: 180,
            child: PieChart(
              PieChartData(
                sectionsSpace: 4,
                centerSpaceRadius: 40,
                sections: ratingDistribution.asMap().entries.map((entry) {
                  final item = entry.value;
                  final percentage = total > 0 ? (item.count / total) * 100 : 0.0;
                  
                  return PieChartSectionData(
                    value: item.count.toDouble(),
                    title: '${percentage.toStringAsFixed(1)}%',
                    color: _getColorForRatingRange(item.range),
                    radius: 70,
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 22),
          // Leyenda abajo del gráfico
          Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: ratingDistribution.map((item) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: _getColorForRatingRange(item.range),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '${item.range}: ${item.count}',
                    style: TextStyle(
                      fontSize: 11,
                      color: colors.onSurface,
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Color _getColorForRatingRange(String range) {
    switch (range) {
      case '0-2':
        return const Color(0xFFE53935); // Rojo más vibrante
      case '2-4':
        return const Color(0xFFFF6B35); // Naranja más vibrante
      case '4-6':
        return const Color(0xFFFFC107); // Amarillo más vibrante
      case '6-8':
        return const Color(0xFF66BB6A); // Verde más vibrante
      case '8-10':
        return const Color(0xFF43A047); // Verde oscuro más vibrante
      default:
        return Colors.grey;
    }
  }
}

// Widget base para cards de gráficos
class _ChartCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _ChartCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colors.outline.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: colors.primary, size: 24),
              const SizedBox(width: 8),
              Text(
                title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }
}