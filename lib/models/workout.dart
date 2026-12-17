import 'program.dart';

class WorkoutSet {
  final String id;
  final String exerciseName;
  final String type;
  final int reps;
  final double? weightKg;

  const WorkoutSet({
    required this.id,
    required this.exerciseName,
    required this.type,
    required this.reps,
    required this.weightKg,
  });

  factory WorkoutSet.fromJson(Map<String, dynamic> json) => WorkoutSet(
        id: json['id'] as String,
        exerciseName: json['exerciseName'] as String,
        type: json['type'] as String,
        reps: json['reps'] as int,
        weightKg: json['weightKg'] == null
            ? null
            : (json['weightKg'] as num).toDouble(),
      );
}

class Workout {
  final String id;
  final String status;
  final String startedAt;
  final int earnedXp;
  final List<PlannedExercise> plan;
  final List<WorkoutSet> sets;

  const Workout({
    required this.id,
    required this.status,
    required this.startedAt,
    required this.earnedXp,
    required this.plan,
    required this.sets,
  });

  factory Workout.fromJson(Map<String, dynamic> json) => Workout(
        id: json['id'] as String,
        status: json['status'] as String,
        startedAt: json['startedAt'] as String,
        earnedXp: json['earnedXp'] as int,
        plan: (json['plan'] as List)
            .map((e) => PlannedExercise.fromJson(e as Map<String, dynamic>))
            .toList(),
        sets: (json['sets'] as List)
            .map((e) => WorkoutSet.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class CompletionResult {
  final int earnedXp;
  final int newTotalXp;
  final bool rankedUp;
  final String newRankName;

  const CompletionResult({
    required this.earnedXp,
    required this.newTotalXp,
    required this.rankedUp,
    required this.newRankName,
  });

  factory CompletionResult.fromJson(Map<String, dynamic> json) =>
      CompletionResult(
        earnedXp: json['earnedXp'] as int,
        newTotalXp: json['newTotalXp'] as int,
        rankedUp: json['rankedUp'] as bool,
        newRankName: json['newRankName'] as String,
      );
}
