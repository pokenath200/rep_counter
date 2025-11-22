import 'package:flutter/material.dart';
import '../models/exercise.dart';
import '../widgets/exercise_tile.dart';
import '../widgets/rep_picker_modal.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';

class SelectExercises extends StatefulWidget {
  const SelectExercises({super.key});

  @override
  State<SelectExercises> createState() => _SelectExercisesState();
}

class _SelectExercisesState extends State<SelectExercises> {
  List<Exercise> exercises = [];

  @override
  void initState() {
    super.initState();
    _loadExercises();
  }

  void _loadExercises() {
    final defaultExercises = [
      Exercise(name: "Pull Ups", reps: 5),
      Exercise(name: "Dips", reps: 5),
      Exercise(name: "Push Ups", reps: 10),
      Exercise(name: "Pike Pushups", reps: 4),
      Exercise(name: "Leg Raises", reps: 10),
      Exercise(name: "Squats", reps: 20),
    ];

    final customExercises = StorageService.getCustomExercises();

    setState(() {
      exercises = [...defaultExercises, ...customExercises];
    });
  }

  List<Exercise> get selectedExercises =>
      exercises.where((e) => e.isSelected).toList();

  void _openRepPicker(Exercise exercise) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => RepPickerModal(
        exercise: exercise,
        onSave: (newReps) {
          setState(() => exercise.reps = newReps);
          _saveCustomExercises();
        },
      ),
    );
  }

  void _addCustomExercise() {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Add Custom Exercise'),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: 'Exercise name',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          textCapitalization: TextCapitalization.words,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                setState(() {
                  exercises.add(
                    Exercise(
                      name: controller.text.trim(),
                      reps: 10,
                      isCustom: true,
                    ),
                  );
                });
                _saveCustomExercises();
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _deleteExercise(Exercise exercise) {
    setState(() {
      exercises.removeWhere((e) => e.name == exercise.name);
    });
    _saveCustomExercises();
  }

  void _saveCustomExercises() {
    final customExercises = exercises.where((e) => e.isCustom).toList();
    StorageService.saveCustomExercises(customExercises);
  }

  void _startSession() {
    if (selectedExercises.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Please select at least one exercise"),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppTheme.errorColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      return;
    }

    Navigator.pushNamed(
      context,
      '/exerciseSession',
      arguments: selectedExercises,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text("Select Exercises")),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryColor.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem(
                  icon: Icons.fitness_center,
                  label: "Selected",
                  value: selectedExercises.length.toString(),
                ),
                Container(
                  width: 1,
                  height: 40,
                  color: Colors.white.withOpacity(0.3),
                ),
                _buildStatItem(
                  icon: Icons.list,
                  label: "Total",
                  value: exercises.length.toString(),
                ),
              ],
            ),
          ),

          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: exercises.length,
              itemBuilder: (context, index) {
                final exercise = exercises[index];
                return ExerciseTile(
                  exercise: exercise,
                  onChanged: () {
                    setState(() {
                      exercise.isSelected = !exercise.isSelected;
                    });
                  },
                  onSettings: () => _openRepPicker(exercise),
                  onDelete: () => _deleteExercise(exercise),
                );
              },
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: OutlinedButton.icon(
                    onPressed: _addCustomExercise,
                    icon: const Icon(Icons.add),
                    label: const Text(
                      "Add Custom Exercise",
                      style: TextStyle(fontSize: 16),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.primaryColor,
                      side: BorderSide(color: AppTheme.primaryColor, width: 2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: _startSession,
                    icon: const Icon(Icons.play_arrow, size: 28),
                    label: const Text(
                      "Start Session",
                      style: TextStyle(fontSize: 18),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.successColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 28),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 14, color: Colors.white.withOpacity(0.9)),
        ),
      ],
    );
  }
}
