// Provider del repositorio de cast
import 'package:cinemapedia_app/domain/repositories/cast_repository.dart';
import 'package:cinemapedia_app/infrastructure/datasources/cast_datasource.dart';
import 'package:cinemapedia_app/infrastructure/repositories/cast_repository_implementation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final castRepositoryProvider = Provider<CastRepository>((ref) {
  return CastRepositoryImplementation(
    castDatasource: CastMovieDbDatasource(),
  );
});