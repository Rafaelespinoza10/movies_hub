class GenreStats {
  final String name;
  final int count;
  final double averageRating;
  GenreStats({
    required this.name,
    required this.count,
    required this.averageRating,
  });
}

class DecadeStats {
  final String decade;
  final int count;
  final double averageRating;
  DecadeStats({
    required this.decade,
    required this.count,
    required this.averageRating,
  });
}

class RaitingDistribution {
  final String range;
  final int count;
  RaitingDistribution({
    required this.range,
    required this.count,
  });
}

