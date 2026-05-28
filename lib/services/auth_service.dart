import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_user.dart';
import 'firestore_service.dart';

class AuthService {
  AuthService({
    FirebaseAuth? firebaseAuth,
    required FirestoreService firestoreService,
  })  : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
        _firestoreService = firestoreService;

  final FirebaseAuth _firebaseAuth;
  final FirestoreService _firestoreService;

  Stream<AppUser?> get authStateChanges {
    return _firebaseAuth.authStateChanges().asyncMap((firebaseUser) async {
      if (firebaseUser == null) {
        return null;
      }
      final profile = await _firestoreService.getUserProfile(firebaseUser.uid);
      if (profile != null) {
        return profile;
      }
      return AppUser(
        uid: firebaseUser.uid,
        email: firebaseUser.email ?? '',
        name: firebaseUser.displayName ?? '',
        phone: firebaseUser.phoneNumber ?? '',
        address: '',
        photoUrl: firebaseUser.photoURL,
        createdAt: firebaseUser.metadata.creationTime,
      );
    });
  }

  AppUser? get currentUser {
    final user = _firebaseAuth.currentUser;
    if (user == null) {
      return null;
    }
    return AppUser(
      uid: user.uid,
      email: user.email ?? '',
      name: user.displayName ?? '',
      phone: user.phoneNumber ?? '',
      address: '',
      photoUrl: user.photoURL,
      createdAt: user.metadata.creationTime,
    );
  }

  String? get currentUserId => _firebaseAuth.currentUser?.uid;

  Future<AppUser> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    final trimmedEmail = email.trim().toLowerCase();
    final trimmedName = name.trim();
    final trimmedPhone = phone.trim();

    final credential = await _firebaseAuth.createUserWithEmailAndPassword(
      email: trimmedEmail,
      password: password,
    );

    final firebaseUser = credential.user;
    if (firebaseUser == null) {
      throw FirebaseAuthException(
        code: 'unknown',
        message: 'Account creation failed. Please try again.',
      );
    }

    await firebaseUser.updateDisplayName(trimmedName);

    final user = AppUser(
      uid: firebaseUser.uid,
      email: trimmedEmail,
      name: trimmedName,
      phone: trimmedPhone,
      address: '',
      photoUrl: null,
      createdAt: DateTime.now(),
    );

    await _firestoreService.createUserProfile(user);
    return user;
  }

  Future<AppUser> login({
    required String email,
    required String password,
  }) async {
    final trimmedEmail = email.trim().toLowerCase();
    final credential = await _firebaseAuth.signInWithEmailAndPassword(
      email: trimmedEmail,
      password: password,
    );

    final firebaseUser = credential.user;
    if (firebaseUser == null) {
      throw FirebaseAuthException(
        code: 'unknown',
        message: 'Sign-in failed. Please try again.',
      );
    }

    final existing = await _firestoreService.getUserProfile(firebaseUser.uid);
    if (existing != null) {
      return existing;
    }

    final fallback = AppUser(
      uid: firebaseUser.uid,
      email: firebaseUser.email ?? trimmedEmail,
      name: firebaseUser.displayName ?? '',
      phone: firebaseUser.phoneNumber ?? '',
      address: '',
      photoUrl: firebaseUser.photoURL,
      createdAt: firebaseUser.metadata.creationTime ?? DateTime.now(),
    );
    await _firestoreService.createUserProfile(fallback);
    return fallback;
  }

  Future<void> logout() async {
    await _firebaseAuth.signOut();
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await _firebaseAuth.sendPasswordResetEmail(email: email.trim().toLowerCase());
  }

  Future<void> updatePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _firebaseAuth.currentUser;
    final email = user?.email;
    if (user == null || email == null) {
      throw FirebaseAuthException(
        code: 'requires-recent-login',
        message: 'Please sign in again to update your password.',
      );
    }

    final credential = EmailAuthProvider.credential(
      email: email,
      password: currentPassword,
    );
    await user.reauthenticateWithCredential(credential);
    await user.updatePassword(newPassword);
  }

  Future<void> reloadCurrentUser() async {
    await _firebaseAuth.currentUser?.reload();
  }
}
