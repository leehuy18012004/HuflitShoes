import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

class UserProvider extends ChangeNotifier {
  GoogleSignInAccount? _googleUser;
  String? _apiName;
  String? _apiEmail;
  String? _apiPhotoUrl;

  bool get isSignedIn => _googleUser != null || _apiEmail != null;

  GoogleSignInAccount? get googleUser => _googleUser;

  String? get email => _googleUser?.email ?? _apiEmail;
  String? get name => _googleUser?.displayName ?? _apiName;
  String? get photoUrl => _googleUser?.photoUrl ?? _apiPhotoUrl;

  void setGoogleUser(GoogleSignInAccount user) {
    _googleUser = user;
    _apiName = null;
    _apiEmail = null;
    _apiPhotoUrl = null;
    notifyListeners();
  }

  void setApiUser({
    required String name,
    required String email,
    String? photoUrl,
  }) {
    _googleUser = null;
    _apiName = name;
    _apiEmail = email;
    _apiPhotoUrl = photoUrl;
    notifyListeners();
  }

  void clearUser() {
    _googleUser = null;
    _apiName = null;
    _apiEmail = null;
    _apiPhotoUrl = null;
    notifyListeners();
  }
}
