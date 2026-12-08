import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService _api;
  final FlutterSecureStorage _storage;

  AuthProvider({ApiService? api, FlutterSecureStorage? storage})
      : _api = api ?? ApiService(),
        _storage = storage ?? const FlutterSecureStorage();
  UserModel? user;
  String? token;
  bool _isAuthenticated = false;
  bool _isBusy = false;

  bool get isAuthenticated => _isAuthenticated;
  bool get isBusy => _isBusy;

  Future<void> login(String email, String password) async {
    await _runAuthRequest(() async {
      final result = await _api.login(email, password);
      _setSession(result);
    });
  }

  Future<void> signup(String email, String password, String displayName, String role) async {
    await _runAuthRequest(() async {
      final result = await _api.signup(email, password, displayName, role);
      _setSession(result);
    });
  }

  void _setSession(Map<String, dynamic> result) {
    user = UserModel.fromJson((result['user'] as Map<String, dynamic>?) ?? result);
    token = result['access_token'] as String?;
    if (token == null || token!.isEmpty) {
      throw Exception('The server did not return an access token.');
    }
    _api.setToken(token);
    _isAuthenticated = true;
    _persistSession();
    notifyListeners();
  }

  Future<void> restoreSession() async {
    final savedToken = await _storage.read(key: 'access_token');
    final savedId = await _storage.read(key: 'user_id');
    final savedEmail = await _storage.read(key: 'user_email');
    if (savedToken == null || savedId == null || savedEmail == null) return;
    token = savedToken;
    user = UserModel(uid: savedId, email: savedEmail, role: 'guardian', displayName: savedEmail);
    _api.setToken(token);
    _isAuthenticated = true;
    notifyListeners();
  }

  Future<void> _persistSession() async {
    await _storage.write(key: 'access_token', value: token);
    await _storage.write(key: 'user_id', value: user?.uid);
    await _storage.write(key: 'user_email', value: user?.email);
  }

  Future<void> _runAuthRequest(Future<void> Function() request) async {
    _isBusy = true;
    notifyListeners();
    try {
      await request();
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _storage.deleteAll();
    user = null;
    token = null;
    _api.setToken(null);
    _isAuthenticated = false;
    notifyListeners();
  }
}
