import 'package:flutter/material.dart';
import '../models/session.dart';
import '../widgets/session_card.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';

class PreviousSessionsPage extends StatefulWidget {
  const PreviousSessionsPage({super.key});

  @override
  State<PreviousSessionsPage> createState() => _PreviousSessionsPageState();
}

class _PreviousSessionsPageState extends State<PreviousSessionsPage> {
  List<Session> sessions = [];

  @override
  void initState() {
    super.initState();
    _loadSessions();
  }

  void _loadSessions() {
    setState(() {
      sessions = StorageService.getSessions();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text("Session History"),
        automaticallyImplyLeading: false,
      ),
      body: sessions.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.history,
                        size: 64,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      "No Sessions Yet",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "Your workout history will appear here after you complete your first session",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark ? AppTheme.darkTextSecondary : AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : RefreshIndicator(
              onRefresh: () async {
                _loadSessions();
              },
              child: ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: sessions.length,
                itemBuilder: (context, index) {
                  final session = sessions[index];
                  return SessionCard(
                    session: session,
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        '/sessionDetail',
                        arguments: session,
                      );
                    },
                  );
                },
              ),
            ),
    );
  }
}