class Exercise {
  final String name;
  int reps;
  bool isSelected;
  final bool isCustom;

  Exercise({
    required this.name,
    required this.reps,
    this.isSelected = false,
    this.isCustom = false,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'reps': reps,
    'isCustom': isCustom,
  };

  factory Exercise.fromJson(Map<String, dynamic> json) => Exercise(
    name: json['name'],
    reps: json['reps'],
    isCustom: json['isCustom'] ?? false,
  );
}