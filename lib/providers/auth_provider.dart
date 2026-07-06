import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';


enum AuthStatus { unknown, authenticated, unauthenticated }


class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  AuthStatus _status = AuthStatus.unknown;
  User? _user;
  bool _isLoading = false;
  String? _errorMessage;

  AuthStatus get status => _status;
  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _status == AuthStatus.authenticated;

  AuthProvider() {
    _authService.authStateChanges.listen((User? user) {
      _user = user;
      _status = user != null
          ? AuthStatus.authenticated
          : AuthStatus.unauthenticated;
      notifyListeners();
    });
  }

  /// -------- تسجيل الدخول --------
  Future<bool> login(String email, String password) async {
    _setLoading(true);
    final error = await _authService.signIn(email: email, password: password);
    _setLoading(false);

    if (error != null) {
      _errorMessage = error;
      notifyListeners();
      return false;
    }
    _errorMessage = null;
    return true;
  }

  /// -------- إنشاء حساب جديد --------
  Future<bool> register(String name, String email, String password) async {
    _setLoading(true);
    final error = await _authService.signUp(
      name: name,
      email: email,
      password: password,
    );
    _setLoading(false);

    if (error != null) {
      _errorMessage = error;
      notifyListeners();
      return false;
    }
    _errorMessage = null;
    return true;
  }

  /// -------- تسجيل الخروج --------
  Future<void> logout() async {
    await _authService.signOut();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
