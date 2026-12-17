import 'package:flutter/material.dart';
import '../models/workout.dart';
import '../services/api_client.dart';

class WorkoutProvider extends ChangeNotifier {
  final ApiClient _api;

  Workout? _workout;

  WorkoutProvider(this._api);

  Workout? get workout => _workout;

  void setWorkout(Workout w) {
    _workout = w;
    notifyListeners();
  }

  void clear() {
    _workout = null;
    notifyListeners();
  }

  Future<void> start() async {
    final data = await _api.post('/api/workouts', {});
    _workout = Workout.fromJson(data as Map<String, dynamic>);
    notifyListeners();
  }

  Future<void> addSet(String exerciseName, int reps, double? weightKg) async {
    final data = await _api.post(
      '/api/workouts/${_workout!.id}/sets',
      {
        'exerciseName': exerciseName,
        'reps': reps,
        'weightKg': weightKg,
      },
    );
    _workout = Workout.fromJson(data as Map<String, dynamic>);
    notifyListeners();
  }

  Future<void> removeSet(String setId) async {
    final data =
        await _api.delete('/api/workouts/${_workout!.id}/sets/$setId');
    _workout = Workout.fromJson(data as Map<String, dynamic>);
    notifyListeners();
  }

  Future<CompletionResult> complete() async {
    final data =
        await _api.post('/api/workouts/${_workout!.id}/complete', {});
    _workout = null;
    notifyListeners();
    return CompletionResult.fromJson(data as Map<String, dynamic>);
  }

  Future<void> cancel() async {
    await _api.post('/api/workouts/${_workout!.id}/cancel', {});
    _workout = null;
    notifyListeners();
  }
}
