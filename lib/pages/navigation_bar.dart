import 'package:flutter/material.dart';
import 'landing_page.dart';
import 'previous_sessions_page.dart';
import 'settings_page.dart';
import '../theme/app_theme.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const LandingPage(),
    const PreviousSessionsPage(),
    const SettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.3 : 0.1),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(24),
          ),
          child: NavigationBar(
            selectedIndex: _currentIndex,
            onDestinationSelected: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            backgroundColor: isDark ? AppTheme.darkCardColor : Colors.white,
            indicatorColor: AppTheme.primaryColor.withOpacity(0.2),
            height: 70,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            destinations: [
              NavigationDestination(
                icon: Icon(
                  Icons.home_outlined,
                  color: _currentIndex == 0 
                      ? AppTheme.primaryColor 
                      : (isDark ? AppTheme.darkTextSecondary : AppTheme.textSecondary),
                ),
                selectedIcon: Icon(
                  Icons.home,
                  color: AppTheme.primaryColor,
                ),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(
                  Icons.history,
                  color: _currentIndex == 1 
                      ? AppTheme.primaryColor 
                      : (isDark ? AppTheme.darkTextSecondary : AppTheme.textSecondary),
                ),
                selectedIcon: Icon(
                  Icons.history,
                  color: AppTheme.primaryColor,
                ),
                label: 'History',
              ),
              NavigationDestination(
                icon: Icon(
                  Icons.settings_outlined,
                  color: _currentIndex == 2 
                      ? AppTheme.primaryColor 
                      : (isDark ? AppTheme.darkTextSecondary : AppTheme.textSecondary),
                ),
                selectedIcon: Icon(
                  Icons.settings,
                  color: AppTheme.primaryColor,
                ),
                label: 'Settings',
              ),
            ],
          ),
        ),
      ),
    );
  }
}