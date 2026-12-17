import 'package:flutter/material.dart';
import '../models/character.dart';
import '../models/program.dart';
import '../models/workout.dart';
import '../services/api_client.dart';

class HomeProvider extends ChangeNotifier {
  final ApiClient _api;

  Character? _character;
  Program? _program;
  Workout? _activeWorkout;
  bool _loading = false;
  String? _error;

  HomeProvider(this._api);

  Character? get character => _character;
  Program? get program => _program;
  Workout? get activeWorkout => _activeWorkout;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        _api.get('/api/character'),
        _api.get('/api/program'),
        _api.get('/api/workouts/active'),
      ]);
      _character = Character.fromJson(results[0] as Map<String, dynamic>);
      _program = Program.fromJson(results[1] as Map<String, dynamic>);
      _activeWorkout = results[2] == null
          ? null
          : Workout.fromJson(results[2] as Map<String, dynamic>);
    } on ApiException catch (e) {
      _error = e.message;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() => load();

  void clearActiveWorkout() {
    _activeWorkout = null;
    notifyListeners();
  }
}
