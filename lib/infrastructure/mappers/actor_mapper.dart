
import 'package:cinemapedia_app/domain/entities/cast.dart';
import 'package:cinemapedia_app/infrastructure/models/movieDb/credits_response.dart';

class ActorMapper{
  static Actor castToEntity(Cast cast) => Actor(
    id: cast.id,
    name: cast.name,
    profilePath: cast.profilePath != null
    ? 'https://image.tmdb.org/t/p/w500${cast.profilePath}'
    : '',
    character: cast.character,
  );
}