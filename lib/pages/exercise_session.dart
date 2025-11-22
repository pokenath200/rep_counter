// pages/exercise_session.dart
import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rep_counter/models/exercise.dart';

class ExerciseSession extends StatefulWidget {
  const ExerciseSession({super.key});

  @override
  State<ExerciseSession> createState() => _ExerciseSessionState();
}

class _ExerciseSessionState extends State<ExerciseSession> {
  // track total reps for this session per exercise
  Map<String, int> sessionTotals = {};
  List<Exercise> selectedExercises = [];

  Timer? _timer;
  int _remainingSeconds = 0; // current countdown display
  bool _isRunning = false;
  bool _isPaused = false;
  bool sessionFinished = false;
  DateTime? _sessionStartTime; // when the timer first starts
  DateTime? _sessionEndTime;

  void _startTimer() {
    if (_remainingSeconds <= 0) return;

    // Record session start time only if it's the first start
    _sessionStartTime ??= DateTime.now();

    setState(() {
      _isRunning = true;
      _isPaused = false;
    });

    if (sessionFinished) {
      sessionFinished = false;
    }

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
        _showSessionTotalsModal();
      }
    });
  }

  Duration? getSessionDuration() {
    Duration? sessionDuration;
    if (_sessionStartTime != null && _sessionEndTime != null) {
      sessionDuration = _sessionEndTime!.difference(_sessionStartTime!);
      sessionDuration = sessionDuration - const Duration(seconds: 1);
    } else {
      sessionDuration = null;
    }
    return sessionDuration;
  }

  void _showSessionTotalsModal() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: Center(
            child: const Text(
              "Session Complete!",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _sessionStartTime != null && _sessionEndTime != null
                    ? "Session Duration: ${getSessionDuration()!.inHours}h "
                          "${getSessionDuration()!.inMinutes % 60}m "
                          "${getSessionDuration()!.inSeconds % 60}s"
                    : "Duration: N/A",
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 16,
                ),
              ),

              const SizedBox(height: 12),

              const Text(
                "Here are your total reps for the session:",
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 12),

              // List exercise totals
              ...selectedExercises.map((exercise) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        exercise.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        sessionTotals[exercise.name].toString(),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                    ],
                  ),
                );
              }),

              const SizedBox(height: 16),

              // Copy button
              ElevatedButton.icon(
                onPressed: () {
                  final text = _buildSessionSummaryText();
                  Clipboard.setData(ClipboardData(text: text));

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Session results copied!"),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
                icon: const Icon(Icons.copy),
                label: const Text("Copy Results"),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Close"),
            ),
          ],
        );
      },
    );
  }

  String _buildSessionSummaryText() {
    return selectedExercises
        .map(
          (exercise) =>
              "${exercise.name}: ${sessionTotals[exercise.name] ?? 0} reps",
        )
        .join(", ");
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
    final mins = seconds ~/ 60;
    final secs = seconds % 60;
    return "${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}";
  }

  void _showTimePicker() {
    int hours = (_remainingSeconds ~/ 3600);
    int minutes = (_remainingSeconds % 3600) ~/ 60;
    int seconds = _remainingSeconds % 60;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 20,
            right: 20,
            top: 20,
          ),
          child: SafeArea(
            child: SizedBox(
              height: 300,
              child: Column(
                children: [
                  const SizedBox(height: 16),
                  const Text(
                    "Set Timer",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 10),

                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Hours picker
                        Expanded(
                          child: CupertinoPicker(
                            itemExtent: 40,
                            scrollController: FixedExtentScrollController(
                              initialItem: hours,
                            ),
                            onSelectedItemChanged: (value) {
                              hours = value;
                            },
                            children: List.generate(
                              24,
                              (i) => Center(
                                child: Text(
                                  i.toString().padLeft(2, '0'),
                                  style: const TextStyle(fontSize: 22),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const Text("h", style: TextStyle(fontSize: 20)),

                        // Minutes picker
                        Expanded(
                          child: CupertinoPicker(
                            itemExtent: 40,
                            scrollController: FixedExtentScrollController(
                              initialItem: minutes,
                            ),
                            onSelectedItemChanged: (value) {
                              minutes = value;
                            },
                            children: List.generate(
                              60,
                              (i) => Center(
                                child: Text(
                                  i.toString().padLeft(2, '0'),
                                  style: const TextStyle(fontSize: 22),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const Text("m", style: TextStyle(fontSize: 20)),

                        // Seconds picker
                        Expanded(
                          child: CupertinoPicker(
                            itemExtent: 40,
                            scrollController: FixedExtentScrollController(
                              initialItem: seconds,
                            ),
                            onSelectedItemChanged: (value) {
                              seconds = value;
                            },
                            children: List.generate(
                              60,
                              (i) => Center(
                                child: Text(
                                  i.toString().padLeft(2, '0'),
                                  style: const TextStyle(fontSize: 22),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const Text("s", style: TextStyle(fontSize: 20)),
                      ],
                    ),
                  ),

                  const SizedBox(height: 10),

                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _remainingSeconds =
                            hours * 3600 + minutes * 60 + seconds;
                      });
                      Navigator.pop(context);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: const Text("Set Time"),
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // initialize totals once when the exercises are passed in
    selectedExercises =
        ModalRoute.of(context)!.settings.arguments as List<Exercise>? ?? [];

    // only initialize if empty to avoid overwriting existing totals
    if (sessionTotals.isEmpty) {
      sessionTotals = {for (var ex in selectedExercises) ex.name: 0};
    }
  }

  void _showEditRepsModal(Exercise exercise) {
    int tempReps = sessionTotals[exercise.name]!;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 20,
            right: 20,
            top: 20,
          ),
          child: StatefulBuilder(
            builder: (context, setModalState) {
              return SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "Edit reps for ${exercise.name}",
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove),
                          onPressed: () => setModalState(() {
                            tempReps = (tempReps - 1).clamp(0, 999);
                          }),
                        ),
                        Text(
                          tempReps.toString(),
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.add),
                          onPressed: () => setModalState(() {
                            tempReps = (tempReps + 1).clamp(0, 999);
                          }),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          sessionTotals[exercise.name] = tempReps;
                        });
                        Navigator.pop(context);
                      },
                      child: const Text("Save"),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Exercise Session"),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 1,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 10.0),
                child: GestureDetector(
                  onTap: _isRunning ? null : _showTimePicker,
                  child: Text(
                    _formatTime(_remainingSeconds),
                    style: TextStyle(
                      fontSize: 50,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue.shade700,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Start / Stop buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (!_isRunning && !_isPaused)
                    ElevatedButton(
                      onPressed: _startTimer,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text("Start"),
                    ),

                  if (_isRunning)
                    ElevatedButton(
                      onPressed: _pauseTimer,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text("Pause"),
                    ),

                  if (_isPaused)
                    ElevatedButton(
                      onPressed: _resumeTimer,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text("Resume"),
                    ),

                  const SizedBox(width: 16),

                  ElevatedButton(
                    onPressed: _stopTimer,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text("Stop"),
                  ),
                ],
              ),

              const SizedBox(height: 30),

              // Exercise buttons grid
              Expanded(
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

                    return InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {
                        setState(() {
                          sessionTotals[exercise.name] = total + exercise.reps;
                        });
                      },
                      child: Ink(
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.blue.shade300,
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Stack(
                          children: [
                            Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    exercise.name,
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    total.toString(),
                                    style: TextStyle(
                                      fontSize: 26,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.blue.shade700,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Pencil button
                            Positioned(
                              bottom: 0,
                              left: 0,
                              child: GestureDetector(
                                onTap: () => _showEditRepsModal(exercise),
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: Colors.blue,
                                    borderRadius: const BorderRadius.only(
                                      topRight: Radius.circular(12),
                                      bottomLeft: Radius.circular(10),
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.edit,
                                    color: Colors.white,
                                    size: 22,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              if (sessionFinished)
                ElevatedButton(
                  onPressed: _showSessionTotalsModal,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: const Text("View Results"),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
