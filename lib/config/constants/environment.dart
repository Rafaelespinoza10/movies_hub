import 'package:flutter_dotenv/flutter_dotenv.dart';

class Environment {
  static String theMovieDbKey = dotenv.env['THE_MOVIE_DB_KEY'] ?? 'No API KEY';
  static String language = 'en-US';
}

enum AppThemeMode {
  light,
  dark,
  system,
}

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