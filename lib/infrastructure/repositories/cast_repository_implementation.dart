import 'package:cinemapedia_app/domain/repositories/cast_repository.dart';
import 'package:cinemapedia_app/domain/datasources/cast_datasource.dart';
import 'package:cinemapedia_app/domain/entities/cast.dart';

class CastRepositoryImplementation extends CastRepository {
  final CastDatasource castDatasource;

  CastRepositoryImplementation({ required this.castDatasource });

  @override
  Future<List<Actor>> getMovieCastByMovieId({ required String movieId }) async {
    return await castDatasource.getMovieCastByMovieId(movieId: movieId);
  }
  
}