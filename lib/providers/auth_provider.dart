import 'package:flutter/foundation.dart';

class AuthProvider extends ChangeNotifier {
  bool _isLoggedIn = false;
  String? _email;

  bool get isLoggedIn => _isLoggedIn;
  String? get email => _email;

  /// Mock login (replace with real auth later)
  void login({required String email}) {
    _email = email;
    _isLoggedIn = true;
    notifyListeners();
  }

  void logout() {
    _email = null;
    _isLoggedIn = false;
    notifyListeners();
  }
} // AI-ASSISTED : เรื่องการออกแบบโค้ด