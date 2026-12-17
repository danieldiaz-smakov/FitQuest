import 'package:flutter/material.dart';
import '../models/profile.dart';
import '../services/api_client.dart';

enum AuthStatus { loading, unauthenticated, needsProfile, authenticated }

class AuthProvider extends ChangeNotifier {
  final ApiClient _api;

  AuthStatus _status = AuthStatus.loading;

  AuthProvider(this._api);

  AuthStatus get status => _status;

  Future<void> init() async {
    final token = await _api.readToken();
    if (token == null) {
      _status = AuthStatus.unauthenticated;
    } else {
      try {
        await _checkProfile();
      } on ApiException {
        _status = AuthStatus.unauthenticated;
      }
    }
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    final data = await _api.post(
      '/api/auth/login',
      {'email': email, 'password': password},
      auth: false,
    ) as Map<String, dynamic>;
    await _api.saveToken(data['token'] as String);
    await _checkProfile();
    notifyListeners();
  }

  Future<void> register(String email, String password) async {
    final data = await _api.post(
      '/api/auth/register',
      {'email': email, 'password': password},
      auth: false,
    ) as Map<String, dynamic>;
    await _api.saveToken(data['token'] as String);
    _status = AuthStatus.needsProfile;
    notifyListeners();
  }

  Future<Profile?> fetchProfile() async {
    final data = await _api.get('/api/profile');
    if (data == null) return null;
    return Profile.fromJson(data as Map<String, dynamic>);
  }

  Future<void> saveProfile(Map<String, dynamic> body) async {
    await _api.put('/api/profile', body);
    _status = AuthStatus.authenticated;
    notifyListeners();
  }

  Future<void> logout() async {
    await _api.deleteToken();
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  Future<void> _checkProfile() async {
    final data = await _api.get('/api/profile');
    if (data == null) {
      _status = AuthStatus.needsProfile;
    } else {
      _status = AuthStatus.authenticated;
    }
  }
}
