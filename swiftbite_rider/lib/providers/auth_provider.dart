
import 'package:flutter/material.dart';

import '../models/rider.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  Rider? _rider;
  bool _isLoading = false;

  Rider? get rider => _rider;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _rider != null;

  Future<void> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final user = await _apiService.login(
        email: email,
        password: password,
      );

      _rider = Rider.fromJson(user);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _apiService.logout();
    _rider = null;
    notifyListeners();
  }
}
