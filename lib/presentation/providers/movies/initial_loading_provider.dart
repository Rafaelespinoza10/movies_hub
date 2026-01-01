import 'package:cinemapedia_app/presentation/providers/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final firstInitialLoadingProvider = StateProvider<bool>((ref) {
  final step1 = ref.watch(nowPlayingMoviesProvider).isEmpty;
  final step2 = ref.watch(popularMoviesProvider).isEmpty;
  final step3 = ref.watch(upcomingMoviesProvider).isEmpty;
  final step4 = ref.watch(topRatedMoviesProvider).isEmpty;
  final step5 = ref.watch(dramaMoviesProvider).isEmpty;
  final step6 = ref.watch(comedyMoviesProvider).isEmpty;
  final step7 = ref.watch(animatedMoviesProvider).isEmpty;
  final step8 = ref.watch(actionMoviesProvider).isEmpty;
  final step9 = ref.watch(horrorMoviesProvider).isEmpty;

  if (step1 || step2 || step3 || step4 || step5 || step6 || step7 || step8 || step9) {
    return true;
  }
  
  return false;
});