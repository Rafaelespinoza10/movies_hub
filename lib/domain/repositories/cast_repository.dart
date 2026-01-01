import 'package:cinemapedia_app/domain/entities/cast.dart';

abstract class CastRepository {
  Future<List<Actor>> getMovieCastByMovieId({ required String movieId });
}