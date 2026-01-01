import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';

class FullScreenLoader extends StatelessWidget {
  const FullScreenLoader({super.key});

  Stream<String> getLoadingMessages() {
    final messages = <String>[
      'Cargando las mejores películas...',
      'Preparando la experiencia...',
      'Buscando contenido increíble...',
      'Casi listo...',
      'Un momento más...',
      'Cargando películas increíbles...',
      'Ya casi terminamos...',
      'Preparando tu experiencia cinematográfica...',
      'Cargando contenido exclusivo...',
      'Solo un segundo más...',
    ];
    return Stream.periodic(const Duration(milliseconds: 1500), (step) {
      return messages[step % messages.length];
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colors.surface,
            colors.surfaceContainerHighest,
          ],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo o icono animado
            FadeInDown(
              delay: const Duration(milliseconds: 100),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [colors.primary, colors.secondary],
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: colors.primary.withOpacity(0.3),
                      blurRadius: 30,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Icon(
                  Icons.movie_rounded,
                  size: 60,
                  color: colors.onPrimary,
                ),
              ),
            ),
            const SizedBox(height: 40),
            
            // Indicador de carga moderno
            FadeIn(
              delay: const Duration(milliseconds: 300),
              child: SizedBox(
                width: 60,
                height: 60,
                child: CircularProgressIndicator(
                  strokeWidth: 4,
                  valueColor: AlwaysStoppedAnimation<Color>(colors.primary),
                  backgroundColor: colors.primary.withOpacity(0.1),
                ),
              ),
            ),
            const SizedBox(height: 40),
            
            // Mensaje animado
            FadeInUp(
              delay: const Duration(milliseconds: 500),
              child: StreamBuilder<String>(
                stream: getLoadingMessages(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return Text(
                      'Cargando...',
                      style: textTheme.titleMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                    );
                  }
                  return AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    transitionBuilder: (child, animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 0.1),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      );
                    },
                    child: Text(
                      snapshot.data!,
                      key: ValueKey(snapshot.data),
                      textAlign: TextAlign.center,
                      style: textTheme.titleMedium?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                        fontSize: 16,
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
            
            // Subtítulo sutil
            FadeInUp(
              delay: const Duration(milliseconds: 700),
              child: Text(
                'Por favor espera',
                style: textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant.withOpacity(0.7),
                  letterSpacing: 0.3,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}