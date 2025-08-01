import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

class UserProvider extends ChangeNotifier {
  GoogleSignInAccount? _user;

  GoogleSignInAccount? get user => _user;

  bool get isSignedIn => _user != null;
  String? get email => _user?.email;
  String? get name => _user?.displayName;
  String? get photoUrl => _user?.photoUrl;

  void setUser(GoogleSignInAccount user) {
    _user = user;
    notifyListeners();
  }

  void clearUser() {
    _user = null;
    notifyListeners();
  }
}
