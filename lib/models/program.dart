class PlannedExercise {
  final String name;
  final String type; // 'Bodyweight' | 'Weighted'
  final int targetSets;
  final int reps;

  const PlannedExercise({
    required this.name,
    required this.type,
    required this.targetSets,
    required this.reps,
  });

  bool get isWeighted => type == 'Weighted';

  factory PlannedExercise.fromJson(Map<String, dynamic> json) => PlannedExercise(
        name: json['name'] as String,
        type: json['type'] as String,
        targetSets: json['targetSets'] as int,
        reps: json['reps'] as int,
      );
}

class LoadReduction {
  final bool applies;
  final List<String> reasons;

  const LoadReduction({required this.applies, required this.reasons});

  factory LoadReduction.fromJson(Map<String, dynamic> json) => LoadReduction(
        applies: json['applies'] as bool,
        reasons: (json['reasons'] as List).map((e) => e as String).toList(),
      );

  String reasonText(String reason) => switch (reason) {
        'Beginner' => 'beginner level',
        'SeniorAge' => 'senior age',
        'HighBodyMassIndex' => 'high BMI',
        _ => reason,
      };
}

class Program {
  final String goal;
  final LoadReduction loadReduction;
  final List<PlannedExercise> exercises;

  const Program({
    required this.goal,
    required this.loadReduction,
    required this.exercises,
  });

  factory Program.fromJson(Map<String, dynamic> json) => Program(
        goal: json['goal'] as String,
        loadReduction: LoadReduction.fromJson(
            json['loadReduction'] as Map<String, dynamic>),
        exercises: (json['exercises'] as List)
            .map((e) => PlannedExercise.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
