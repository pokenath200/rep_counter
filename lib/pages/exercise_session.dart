import 'dart:async';
import 'package:flutter/material.dart';
import '../models/exercise.dart';
import '../models/session.dart';
import '../widgets/exercise_button.dart';
import '../widgets/session_complete_modal.dart';
import '../widgets/edit_reps_modal.dart';
import '../widgets/time_picker_modal.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';

class ExerciseSession extends StatefulWidget {
  const ExerciseSession({super.key});

  @override
  State<ExerciseSession> createState() => _ExerciseSessionState();
}

class _ExerciseSessionState extends State<ExerciseSession> {
  Map<String, int> sessionTotals = {};
  List<Exercise> selectedExercises = [];

  Timer? _timer;
  int _remainingSeconds = 0;
  bool _isRunning = false;
  bool _isPaused = false;
  bool sessionFinished = false;
  DateTime? _sessionStartTime;
  DateTime? _sessionEndTime;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    selectedExercises =
        ModalRoute.of(context)!.settings.arguments as List<Exercise>? ?? [];
    if (sessionTotals.isEmpty) {
      sessionTotals = {for (var ex in selectedExercises) ex.name: 0};
      _remainingSeconds = StorageService.getDefaultTimer();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    if (_remainingSeconds <= 0) return;
    _sessionStartTime ??= DateTime.now();

    setState(() {
      _isRunning = true;
      _isPaused = false;
      if (sessionFinished) sessionFinished = false;
    });

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() => _remainingSeconds--);
      } else {
        timer.cancel();
        setState(() {
          _sessionEndTime ??= DateTime.now();
          _isRunning = false;
          _isPaused = false;
          sessionFinished = true;
        });
        _showSessionComplete();
      }
    });
  }

  void _pauseTimer() {
    if (!_isRunning) return;
    setState(() {
      _isRunning = false;
      _isPaused = true;
    });
    _timer?.cancel();
  }

  void _resumeTimer() {
    if (!_isPaused) return;
    _startTimer();
  }

  void _stopTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _isPaused = false;
      _remainingSeconds = 0;
    });
  }

  String _formatTime(int seconds) {
    final hours = seconds ~/ 3600;
    final mins = (seconds % 3600) ~/ 60;
    final secs = seconds % 60;
    
    if (hours > 0) {
      return "${hours.toString().padLeft(2, '0')}:${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}";
    }
    return "${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}";
  }

  Duration? getSessionDuration() {
    if (_sessionStartTime != null && _sessionEndTime != null) {
      return _sessionEndTime!.difference(_sessionStartTime!) -
          const Duration(seconds: 1);
    }
    return null;
  }

  void _showSessionComplete() async {
    // Save session to storage
    if (_sessionStartTime != null && _sessionEndTime != null) {
      final session = Session(
        startTime: _sessionStartTime!,
        endTime: _sessionEndTime!,
        exerciseTotals: Map.from(sessionTotals),
        duration: getSessionDuration()!,
      );
      await StorageService.saveSession(session);
    }

    if (!mounted) return;
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => SessionCompleteModal(
        sessionTotals: sessionTotals,
        selectedExercises: selectedExercises,
        duration: getSessionDuration(),
        onClose: () {
          Navigator.pop(context); // Close modal
          Navigator.pop(context); // Return to home
        },
      ),
    );
  }

  void _showEditRepsModal(Exercise exercise) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => EditRepsModal(
        exercise: exercise,
        currentReps: sessionTotals[exercise.name]!,
        onSave: (newReps) {
          setState(() {
            sessionTotals[exercise.name] = newReps;
          });
        },
      ),
    );
  }

  void _showTimePicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => TimePickerModal(
        initialSeconds: _remainingSeconds,
        onTimeSet: (seconds) {
          setState(() => _remainingSeconds = seconds);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Workout Session"),
        actions: [
          if (sessionFinished)
            IconButton(
              icon: const Icon(Icons.summarize),
              onPressed: _showSessionComplete,
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.all(20),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.primaryColor,
                    AppTheme.secondaryColor,
                  ],
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryColor.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Text(
                    "Time Remaining",
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.9),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: _isRunning ? null : _showTimePicker,
                    child: Text(
                      _formatTime(_remainingSeconds),
                      style: const TextStyle(
                        fontSize: 56,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (!_isRunning && !_isPaused)
                        _buildControlButton(
                          icon: Icons.play_arrow,
                          label: "Start",
                          color: AppTheme.successColor,
                          onPressed: _startTimer,
                        ),
                      if (_isRunning)
                        _buildControlButton(
                          icon: Icons.pause,
                          label: "Pause",
                          color: AppTheme.warningColor,
                          onPressed: _pauseTimer,
                        ),
                      if (_isPaused)
                        _buildControlButton(
                          icon: Icons.play_arrow,
                          label: "Resume",
                          color: AppTheme.successColor,
                          onPressed: _resumeTimer,
                        ),
                      const SizedBox(width: 12),
                      _buildControlButton(
                        icon: Icons.stop,
                        label: "Stop",
                        color: AppTheme.errorColor,
                        onPressed: _stopTimer,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: GridView.builder(
                  itemCount: selectedExercises.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 3 / 2,
                  ),
                  itemBuilder: (context, index) {
                    final exercise = selectedExercises[index];
                    final total = sessionTotals[exercise.name]!;

                    return ExerciseButton(
                      exercise: exercise,
                      totalReps: total,
                      onTap: () {
                        setState(() {
                          sessionTotals[exercise.name] = total + exercise.reps;
                        });
                      },
                      onEdit: () => _showEditRepsModal(exercise),
                    );
                  },
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 24),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}