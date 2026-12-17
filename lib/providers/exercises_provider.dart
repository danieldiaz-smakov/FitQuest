import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/exercise.dart';
import '../services/api_client.dart';

class ExercisesProvider extends ChangeNotifier {
  static const _favKey = 'favorites';

  final ApiClient _api;

  List<Exercise> _all = [];
  Set<String> _favoriteIds = {};
  String _query = '';
  bool _showFavoritesOnly = false;
  bool _loading = false;
  String? _error;
  Timer? _debounce;

  ExercisesProvider(this._api);

  bool get loading => _loading;
  String? get error => _error;
  bool get showFavoritesOnly => _showFavoritesOnly;
  int get favoriteCount => _favoriteIds.length;

  List<Exercise> get displayed {
    var list = _showFavoritesOnly
        ? _all.where((e) => _favoriteIds.contains(e.id)).toList()
        : List<Exercise>.from(_all);
    if (_query.isNotEmpty) {
      final q = _query.toLowerCase();
      list = list.where((e) => e.name.toLowerCase().contains(q)).toList();
    }
    return list;
  }

  bool isFavorite(String id) => _favoriteIds.contains(id);

  Exercise? findById(String id) {
    try {
      return _all.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      await _loadFavorites();
      final data = await _api.get('/api/exercises') as List;
      _all = data
          .map((e) => Exercise.fromJson(e as Map<String, dynamic>))
          .toList();
    } on ApiException catch (e) {
      _error = e.message;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      _query = value;
      notifyListeners();
    });
  }

  void toggleFavoritesFilter() {
    _showFavoritesOnly = !_showFavoritesOnly;
    notifyListeners();
  }

  Future<void> toggleFavorite(String id) async {
    if (_favoriteIds.contains(id)) {
      _favoriteIds = Set.from(_favoriteIds)..remove(id);
    } else {
      _favoriteIds = {..._favoriteIds, id};
    }
    notifyListeners();
    await _saveFavorites();
  }

  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_favKey);
    if (raw == null) return;
    final list = jsonDecode(raw) as List;
    _favoriteIds = list.map((e) => e as String).toSet();
  }

  Future<void> _saveFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_favKey, jsonEncode(_favoriteIds.toList()));
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
