import 'package:dio/dio.dart';
import 'package:cinemapedia_app/infrastructure/mappers/actor_mapper.dart';
import 'package:cinemapedia_app/infrastructure/models/movieDb/credits_response.dart';
import 'package:cinemapedia_app/config/constants/environment.dart';
import 'package:cinemapedia_app/domain/datasources/cast_datasource.dart';
import 'package:cinemapedia_app/domain/entities/cast.dart';

class CastMovieDbDatasource extends CastDatasource {
  final dio = Dio(
    BaseOptions(
      baseUrl: 'https://api.themoviedb.org/3',
      queryParameters: {
        'api_key': Environment.theMovieDbKey,
        'language': Environment.language,
      },
    ),
  );

  @override
  Future<List<Actor>> getMovieCastByMovieId({ required String movieId }) async {
    final response = await dio.get('/movie/$movieId/credits');
    final creditsResponse = CreditsResponseModel.fromJson(response.data);
    List<Actor> actors = creditsResponse.cast.map(
      (cast) => ActorMapper.castToEntity(cast)).toList();
    return actors;
  }
}