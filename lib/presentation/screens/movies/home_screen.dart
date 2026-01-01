import 'package:flutter/material.dart';
import 'package:cinemapedia_app/presentation/widgets/widgets.dart';
import 'package:go_router/go_router.dart';

class HomeScreen extends StatefulWidget {
  static const String name = 'home_screen';
  final StatefulNavigationShell navigationShell;

  const HomeScreen({super.key, required this.navigationShell});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  double _dragStartX = 0.0;
  bool _isDragging = false;
  late AnimationController _fadeController;
  int _previousIndex = 0;

  @override
  void initState() {
    super.initState();
    _previousIndex = widget.navigationShell.currentIndex;
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeController.forward();
  }

  @override
  void didUpdateWidget(HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.navigationShell.currentIndex != _previousIndex) {
      _previousIndex = widget.navigationShell.currentIndex;
      // Animar el cambio
      _fadeController.reset();
      _fadeController.forward();
    }
  }

  void _onHorizontalDragStart(DragStartDetails details) {
    _dragStartX = details.globalPosition.dx;
    _isDragging = true;
  }

  void _onHorizontalDragUpdate(DragUpdateDetails details) {
    if (!_isDragging) return;
    
    final double deltaX = details.globalPosition.dx - _dragStartX;
    final double threshold = 80.0; // Umbral para activar el cambio
    
    if (deltaX.abs() > threshold) {
      _isDragging = false;
      final int currentIndex = widget.navigationShell.currentIndex;
      
      if (deltaX > 0) {
        // Swipe hacia la derecha (ir a la pestaña anterior)
        if (currentIndex > 0) {
          widget.navigationShell.goBranch(currentIndex - 1);
        }
      } else {
        // Swipe hacia la izquierda (ir a la pestaña siguiente)
        if (currentIndex < 3) {
          widget.navigationShell.goBranch(currentIndex + 1);
        }
      }
    }
  }

  void _onHorizontalDragEnd(DragEndDetails details) {
    _isDragging = false;
  }

  void _onItemTapped(int index) {
    if (index == widget.navigationShell.currentIndex) return;
    
    widget.navigationShell.goBranch(
      index,
      initialLocation: index == widget.navigationShell.currentIndex,
    );
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onHorizontalDragStart: _onHorizontalDragStart,
        onHorizontalDragUpdate: _onHorizontalDragUpdate,
        onHorizontalDragEnd: _onHorizontalDragEnd,
        child: FadeTransition(
          opacity: _fadeController,
          child: widget.navigationShell,
        ),
      ),
      bottomNavigationBar: CustomBottomNavigationbar(
        navigationShell: widget.navigationShell,
        onItemTapped: _onItemTapped,
      ),
    );
  }
}