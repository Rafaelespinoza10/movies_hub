class VideoResponse {
  final List<VideoModel> results;

  VideoResponse({
    required this.results,
  });

  factory VideoResponse.fromJson(Map<String, dynamic> json) {
    return VideoResponse(
      results: json['results'] != null
          ? (json['results'] as List)
              .map((video) => VideoModel.fromJson(video))
              .toList()
          : [],
    );
  }
}

class VideoModel {
  final String id;
  final String key;
  final String name;
  final String site;
  final String type;
  final bool official;

  VideoModel({
    required this.id,
    required this.key,
    required this.name,
    required this.site,
    required this.type,
    required this.official,
  });

  factory VideoModel.fromJson(Map<String, dynamic> json) {
    return VideoModel(
      id: json['id']?.toString() ?? '',
      key: json['key']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      site: json['site']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
      official: json['official'] ?? false,
    );
  }
}
