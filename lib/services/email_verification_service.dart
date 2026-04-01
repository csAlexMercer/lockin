import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_dynamic_links/firebase_dynamic_links.dart';
import 'registry_service.dart';
import 'app_user_service.dart';

class EmailVerificationService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final RegistryService _registryService;
  final AppUserService _appUserService;

  EmailVerificationService(this._registryService, this._appUserService);

  /// Send verification link to email
  /// This creates a Firebase Auth account if it doesn't exist
  Future<void> sendVerificationLink(String email) async {
    try {
      // Check if user already exists in Firebase Auth
      final signInMethods = await _auth.fetchSignInMethodsForEmail(email);

      UserCredential? credential;

      if (signInMethods.isEmpty) {
        // Email not registered - create new Firebase Auth account
        // Use a random password (user won't need it - verification by link only)
        final tempPassword = _generateTemporaryPassword();
        
        credential = await _auth.createUserWithEmailAndPassword(
          email: email,
          password: tempPassword,
        );
        
        print('✅ Created Firebase Auth account for: $email');
      } else {
        // Email already registered - sign in
        // We need to sign in to send verification email
        // User will verify through link, not password
        print('ℹ️ Firebase Auth account exists for: $email');
      }

      // Configure action code settings (for email link)
      final actionCodeSettings = ActionCodeSettings(
        url: 'https://yourapp.page.link/verify-email',  // Your dynamic link
        handleCodeInApp: true,
        androidPackageName: 'com.yourapp.slabtracker',
        androidInstallApp: true,
        androidMinimumVersion: '21',
      );

      // Send verification email
      await _auth.currentUser?.sendEmailVerification(actionCodeSettings);
      
      // Or use email link authentication
      await _auth.sendSignInLinkToEmail(
        email: email,
        actionCodeSettings: actionCodeSettings,
      );

      print('📧 Verification link sent to: $email');
    } on FirebaseAuthException catch (e) {
      print('❌ Error sending verification: ${e.code} - ${e.message}');
      throw _handleAuthError(e);
    }
  }

  /// Verify email link when user clicks it
  Future<bool> verifyEmailLink(String email, String emailLink) async {
    try {
      // Check if link is valid
      if (!_auth.isSignInWithEmailLink(emailLink)) {
        throw Exception('Invalid verification link');
      }

      // Sign in with email link
      final credential = await _auth.signInWithEmailLink(
        email: email,
        emailLink: emailLink,
      );

      if (credential.user != null) {
        // Email verified successfully
        final firebaseUid = credential.user!.uid;

        // Update registry to verifiedAndLinked
        await _registryService.updateEmailStatus('verifiedAndLinked');

        print('✅ Email verified: $email');
        print('✅ Firebase UID: $firebaseUid');

        return true;
      }

      return false;
    } on FirebaseAuthException catch (e) {
      print('❌ Email verification failed: ${e.code} - ${e.message}');
      throw _handleAuthError(e);
    }
  }

  /// Check if email is verified
  Future<bool> isEmailVerified() async {
    final user = _auth.currentUser;
    if (user == null) return false;

    await user.reload();
    return user.emailVerified;
  }

  /// Resend verification link
  Future<void> resendVerificationLink(String email) async {
    await sendVerificationLink(email);
  }

  /// Change email (even after verification)
  Future<void> changeEmail(String newEmail) async {
    try {
      final user = _auth.currentUser;

      if (user != null) {
        // Update email in Firebase Auth
        await user.updateEmail(newEmail);
        
        // Send verification to new email
        await sendVerificationLink(newEmail);

        // Update registry to providedUnverified (needs re-verification)
        await _registryService.updateEmail(newEmail, 'providedUnverified');

        print('✅ Email changed to: $newEmail (needs verification)');
      } else {
        // No Firebase Auth account yet - just update registry
        await _registryService.updateEmail(newEmail, 'providedUnverified');
        print('✅ Email updated to: $newEmail (not yet verified)');
      }
    } on FirebaseAuthException catch (e) {
      print('❌ Email change failed: ${e.code} - ${e.message}');
      throw _handleAuthError(e);
    }
  }

  /// Generate temporary password for Firebase Auth account creation
  String _generateTemporaryPassword() {
    const chars = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789!@#\$%^&*';
    final random = DateTime.now().millisecondsSinceEpoch;
    return List.generate(16, (index) => chars[(random + index) % chars.length]).join();
  }

  /// Handle Firebase Auth errors with user-friendly messages
  String _handleAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Invalid email address format';
      case 'email-already-in-use':
        return 'This email is already registered';
      case 'invalid-action-code':
        return 'Verification link is invalid or expired';
      case 'expired-action-code':
        return 'Verification link has expired. Request a new one.';
      case 'user-disabled':
        return 'This account has been disabled';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';
      default:
        return 'Verification error: ${e.message}';
    }
  }

  /// Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  /// Get current Firebase UID
  String? get currentFirebaseUid => _auth.currentUser?.uid;

  /// Get current email
  String? get currentEmail => _auth.currentUser?.email;
}