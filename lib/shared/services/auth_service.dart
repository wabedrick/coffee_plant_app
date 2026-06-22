import 'package:firebase_auth/firebase_auth.dart';
import 'package:dartz/dartz.dart';

/// Authentication service for Firebase Auth operations
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Get current user
  User? get currentUser => _auth.currentUser;

  /// Get auth state stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Check if user is logged in
  bool get isLoggedIn => _auth.currentUser != null;

  /// Sign in with email and password
  Future<Either<String, User>> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user != null) {
        return Right(credential.user!);
      } else {
        return const Left('Sign in failed. Please try again.');
      }
    } on FirebaseAuthException catch (e) {
      return Left(_getAuthErrorMessage(e));
    } catch (e) {
      return Left('An unexpected error occurred: $e');
    }
  }

  /// Register with email and password
  Future<Either<String, User>> registerWithEmailPassword({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user != null) {
        // Update display name
        await credential.user!.updateDisplayName(displayName);
        await credential.user!.reload();
        return Right(_auth.currentUser!);
      } else {
        return const Left('Registration failed. Please try again.');
      }
    } on FirebaseAuthException catch (e) {
      return Left(_getAuthErrorMessage(e));
    } catch (e) {
      return Left('An unexpected error occurred: $e');
    }
  }

  /// Sign out
  Future<Either<String, void>> signOut() async {
    try {
      await _auth.signOut();
      return const Right(null);
    } catch (e) {
      return Left('Sign out failed: $e');
    }
  }

  /// Reset password
  Future<Either<String, void>> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      return const Right(null);
    } on FirebaseAuthException catch (e) {
      return Left(_getAuthErrorMessage(e));
    } catch (e) {
      return Left('Password reset failed: $e');
    }
  }

  /// Delete account
  Future<Either<String, void>> deleteAccount() async {
    try {
      await _auth.currentUser?.delete();
      return const Right(null);
    } on FirebaseAuthException catch (e) {
      return Left(_getAuthErrorMessage(e));
    } catch (e) {
      return Left('Account deletion failed: $e');
    }
  }

  /// Get user-friendly error messages
  String _getAuthErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No user found with this email address.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'invalid-email':
        return 'Invalid email address format.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'operation-not-allowed':
        return 'Email/password sign in is not enabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'requires-recent-login':
        return 'Please sign in again to perform this action.';
      default:
        return e.message ?? 'Authentication error occurred.';
    }
  }
}
