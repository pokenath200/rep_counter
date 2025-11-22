import 'package:flutter/material.dart';
import '../widgets/landing_card.dart';
import '../theme/app_theme.dart';

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 40),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppTheme.primaryColor,
                          AppTheme.secondaryColor,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.fitness_center,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "RepTracker",
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: isDark
                              ? AppTheme.darkTextPrimary
                              : AppTheme.textPrimary,
                          letterSpacing: -1,
                        ),
                      ),
                      Text(
                        "Calisthenics Endurance Workout Tracker",
                        style: TextStyle(
                          fontSize: 14,
                          color: isDark
                              ? AppTheme.darkTextSecondary
                              : AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 48),

              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: LandingCard(
                        icon: Icons.play_circle_fill,
                        title: "New Session",
                        subtitle: "Start tracking a new workout session",
                        iconColor: AppTheme.successColor,
                        onTap: () => Navigator.pushNamed(context, '/home'),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Expanded(
                      child: LandingCard(
                        icon: Icons.history,
                        title: "History",
                        subtitle: "View past sessions",
                        iconColor: AppTheme.accentColor,
                        onTap: () =>
                            Navigator.pushNamed(context, '/previousSessions'),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Expanded(
                      child: LandingCard(
                        icon: Icons.settings,
                        title: "Settings",
                        subtitle: "App preferences",
                        iconColor: AppTheme.textSecondary,
                        onTap: () => Navigator.pushNamed(context, '/settings'),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
