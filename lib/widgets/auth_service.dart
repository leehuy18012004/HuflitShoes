import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:provider/provider.dart';
import 'user_provider.dart';

class AuthService {
  static final GoogleSignIn _googleSignIn = GoogleSignIn();

  static Future<GoogleSignInAccount?> signInWithGoogle(
    BuildContext context,
  ) async {
    try {
      final account = await _googleSignIn.signIn();
      if (account != null) {
        Provider.of<UserProvider>(context, listen: false).setUser(account);
      }
      return account;
    } catch (error) {
      print("Google sign-in error: $error");
      return null;
    }
  }

  static Future<void> signOut(BuildContext context) async {
    await _googleSignIn.signOut();
    Provider.of<UserProvider>(context, listen: false).clearUser();
  }
}
