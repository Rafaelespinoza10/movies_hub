import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';


  
class CustomBottomNavigationbar extends StatelessWidget {
  final StatefulNavigationShell navigationShell;
  final Function(int)? onItemTapped;
  
  const CustomBottomNavigationbar({
    super.key, 
    required this.navigationShell,
    this.onItemTapped,
  });

  void _onItemTapped(BuildContext context, int index) {
    if (onItemTapped != null) {
      onItemTapped!(index);
    } else {
      navigationShell.goBranch(
        index,
        initialLocation: index == navigationShell.currentIndex,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    
    return BottomNavigationBar(
    
      type: BottomNavigationBarType.fixed,
      elevation: 0,
      backgroundColor: colors.surface.withOpacity(0.95),
      selectedItemColor: colors.primary,
      unselectedItemColor: colors.onSurfaceVariant.withOpacity(0.6),
      selectedLabelStyle: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.5,
      ),
      unselectedLabelStyle: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.3,
      ),
      selectedIconTheme: IconThemeData(
        size: 26,
        color: colors.primary,
      ),
      unselectedIconTheme: IconThemeData(
        size: 24,
        color: colors.onSurfaceVariant.withOpacity(0.6),
      ),
      showSelectedLabels: true,
      showUnselectedLabels: true,
      currentIndex: navigationShell.currentIndex,
      onTap: (value) => _onItemTapped(context, value),
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home_rounded),
          activeIcon: Icon(Icons.home),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.explore_outlined),
          activeIcon: Icon(Icons.explore),
          label: 'Discover',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.favorite_outline_rounded),
          activeIcon: Icon(Icons.favorite_rounded),
          label: 'Favorites',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.bar_chart_outlined),
          activeIcon: Icon(Icons.bar_chart),
          label: 'Stats',
        ),
      ],
    );
  }
}