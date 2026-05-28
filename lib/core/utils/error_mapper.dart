import 'package:firebase_auth/firebase_auth.dart';

String mapErrorToMessage(Object error) {
  if (error is FirebaseAuthException) {
    switch (error.code) {
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Your email or password is incorrect.';
      case 'email-already-in-use':
        return 'That email address is already in use.';
      case 'operation-not-allowed':
        return 'Email/password sign-in is disabled. Enable it in the Firebase console.';
      case 'weak-password':
        return 'Please choose a stronger password (at least 6 characters).';
      case 'too-many-requests':
        return 'Too many attempts. Please try again in a moment.';
      case 'network-request-failed':
        return 'Network error. Please check your connection and try again.';
      case 'requires-recent-login':
        return 'Please sign in again to complete this action.';
      default:
        return error.message ?? 'Authentication failed. Please try again.';
    }
  }

  if (error is FirebaseException) {
    switch (error.code) {
      case 'permission-denied':
        return 'You don\'t have permission to perform this action.';
      case 'unavailable':
        return 'Service is temporarily unavailable. Please try again.';
      case 'not-found':
        return 'The requested data was not found.';
      case 'already-exists':
        return 'That record already exists.';
      case 'cancelled':
        return 'The operation was cancelled.';
      default:
        return error.message ?? 'Something went wrong. Please try again.';
    }
  }

  if (error is StateError || error is ArgumentError) {
    return error.toString().replaceFirst('Bad state: ', '');
  }

  return 'Something went wrong. Please try again.';
}

bool isFirestoreNotFound(Object error) {
  return error is FirebaseException && error.code == 'not-found';
}
