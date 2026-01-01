import 'package:cinemapedia_app/infrastructure/datasources/moviedb_datasource.dart';
import 'package:cinemapedia_app/infrastructure/repositories/movie_repository_implementation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';


// This repositoy is singleton
final movieRepositoryProvider = Provider<MovieRepositoryImplementation>((ref){
  return MovieRepositoryImplementation(MovieDbDatasource());
});


final movieRepositoryPopularProvider = Provider<MovieRepositoryImplementation>((ref){
  return MovieRepositoryImplementation(MovieDbDatasource());
});
