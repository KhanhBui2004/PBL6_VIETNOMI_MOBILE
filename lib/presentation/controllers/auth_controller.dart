import 'package:flutter/material.dart';
import '../../data/services/auth/auth_service.dart';
import '../../data/models/user_model.dart';

class AuthController extends ChangeNotifier {
  final AuthService _authService = AuthService();

  bool isLoading = false;
  User? currentUser;

  Future<void> login(String username, String password) async {
    try {
      isLoading = true;
      notifyListeners();
      currentUser = await _authService.login(username, password);
    } catch (e) {
      rethrow;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  bool get isLoggedIn => currentUser != null;
}
