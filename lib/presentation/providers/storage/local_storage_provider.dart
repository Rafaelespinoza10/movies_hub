import 'package:cinemapedia_app/infrastructure/repositories/local_storage_repository_implementation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cinemapedia_app/infrastructure/datasources/drift_local_datasource.dart';

final localStorageRepositoryProvider = Provider((ref) {
  return  LocalStorageRepositoryImplementation(datasource: DriftLocalDatasource());
});


