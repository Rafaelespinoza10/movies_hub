import 'package:cinemapedia_app/domain/entities/cast.dart';

abstract class CastDatasource {
  Future<List<Actor>> getMovieCastByMovieId({ required String movieId });
}