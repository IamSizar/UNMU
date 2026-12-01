// Revokes the user's Sign in with Apple token before account deletion,
// as App Store guideline 5.1.1(v) requires for apps offering Apple sign-in.
import 'dart:io' show Platform;

import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

class AppleRevokeService {
  AppleRevokeService._();

  /// True when the signed-in Firebase user is linked to Apple on iOS.
  static bool get isAppleLinked {
    if (!Platform.isIOS) return false;
    final user = fb_auth.FirebaseAuth.instance.currentUser;
    if (user == null) return false;
    return user.providerData.any((p) => p.providerId == 'apple.com');
  }

  /// Asks Apple for a fresh authorization code and revokes the token.
  /// Returns an error message, or null when revoked or nothing to revoke.
  static Future<String?> revokeIfLinked() async {
    if (!isAppleLinked) return null;
    try {
      final apple = await SignInWithApple.getAppleIDCredential(scopes: const []);
      await fb_auth.FirebaseAuth.instance
          .revokeTokenWithAuthorizationCode(apple.authorizationCode);
      return null;
    } on SignInWithAppleAuthorizationException catch (e) {
      return e.code == AuthorizationErrorCode.canceled ? 'canceled' : e.message;
    } on fb_auth.FirebaseAuthException catch (e) {
      return e.message ?? e.code;
    }
  }
}
