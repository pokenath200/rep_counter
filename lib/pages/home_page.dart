import 'package:flutter/material.dart';
import 'package:rep_counter/models/exercise.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<Exercise> exercises = [
    Exercise(name: "Pull Ups", reps: 5),
    Exercise(name: "Dips", reps: 5),
    Exercise(name: "Push Ups", reps: 10),
    Exercise(name: "Pike Pushups", reps: 4),
    Exercise(name: "Leg Raises", reps: 10),
    Exercise(name: "Squats", reps: 20),
  ];

  // method to get the selected exercises when the submit button is pushed
  List<Exercise> getSelectedExercises() {
    return exercises.where((e) => e.isSelected).toList();
  }

  void openRepPicker(BuildContext context, Exercise exercise) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true, // match the second modal
    builder: (_) {
      int tempValue = exercise.reps;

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
                  // MATCHING HEADER STYLE
                  Text(
                    "Select reps per set for ${exercise.name}",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // MATCHING COUNTER ROW STYLE
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove),
                        onPressed: () => setModalState(() {
                          tempValue = (tempValue - 1).clamp(1, 500);
                        }),
                      ),
                      Text(
                        tempValue.toString(),
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add),
                        onPressed: () => setModalState(() {
                          tempValue = (tempValue + 1).clamp(1, 500);
                        }),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // MATCHING SAVE BUTTON
                  ElevatedButton(
                    onPressed: () {
                      setState(() => exercise.reps = tempValue);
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
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              // TITLE
              Center(
                child: Text(
                  "Select Exercises",
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),

              const SizedBox(height: 15),

              Divider(
                thickness: 1,
                color: Colors.grey,
              ),

              const SizedBox(height: 15),

              // CHECKLIST OF EXERCISES
              Expanded(
                child: ListView(
                  children: exercises.map((exercise) {
                    return CheckboxListTile(
                      controlAffinity: ListTileControlAffinity.leading,
                      title: Row(
                        children: [
                          Expanded(
                            child: Text(
                              exercise.name,
                              style: const TextStyle(fontSize: 18),
                            ),
                          ),
                        ],
                      ),
                      secondary: 
                      IconButton(
                        icon: const Icon(Icons.settings),
                        onPressed: () => openRepPicker(context, exercise),
                      ),
                      value: exercise.isSelected,
                      onChanged: (value) {
                        setState(() {
                          exercise.isSelected = value ?? false;
                        });
                      },
                    );
                  }
                  ).toList(),
                ),
              ),

              const SizedBox(height: 12),

              // SUBMIT BUTTON
              Padding(
                padding: const EdgeInsets.only(bottom: 20.0),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pushNamed(
                        context,
                        '/exerciseSession',
                        arguments: getSelectedExercises(),
                      );
                      print(getSelectedExercises().map((exercise) => [exercise.name, exercise.reps]));
                    },
                    child: const Text(
                      "Submit",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
