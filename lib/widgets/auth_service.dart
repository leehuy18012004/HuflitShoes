import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/user_provider.dart';

class AuthService {
  static final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
  );

  /// Đăng nhập Google
  static Future<GoogleSignInAccount?> signInWithGoogle(
    BuildContext context,
  ) async {
    try {
      final account = await _googleSignIn.signIn();
      if (account != null) {
        await _saveGoogleUser(context, account);
      }
      return account;
    } catch (error) {
      print("Google sign-in error: $error");
      return null;
    }
  }

  static Future<GoogleSignInAccount?> signInSilently(
    BuildContext context,
  ) async {
    try {
      final account = await _googleSignIn.signInSilently(suppressErrors: true);
      if (account != null) {
        await _saveGoogleUser(context, account);
      }
      return account;
    } catch (error) {
      print("Silent sign-in error: $error");
      return null;
    }
  }

  /// Lưu thông tin Google vào Provider & SharedPreferences
  static Future<void> _saveGoogleUser(
    BuildContext context,
    GoogleSignInAccount account,
  ) async {
    // Lưu vào Provider
    Provider.of<UserProvider>(context, listen: false).setGoogleUser(account);

    // Lưu vào SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('loginType', 'google');
    await prefs.setString('name', account.displayName ?? '');
    await prefs.setString('email', account.email);
    await prefs.setString('photoUrl', account.photoUrl ?? '');
  }

  /// Đăng xuất Google
  static Future<void> signOut(BuildContext context) async {
    await _googleSignIn.signOut();
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    Provider.of<UserProvider>(context, listen: false).clearUser();
  }
}
