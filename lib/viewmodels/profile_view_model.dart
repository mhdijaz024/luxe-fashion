import 'dart:io';

import '../core/utils/error_mapper.dart';
import '../models/app_user.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';
import 'base_view_model.dart';

class ProfileViewModel extends BaseViewModel {
  ProfileViewModel({
    required this.firestoreService,
    required this.authService,
    required this.storageService,
    required this.userId,
  });

  final FirestoreService firestoreService;
  final AuthService authService;
  final StorageService storageService;
  final String? userId;

  bool _initialized = false;
  AppUser? user;

  Future<void> initialize() async {
    if (_initialized) {
      return;
    }

    _initialized = true;
    await loadProfile();
  }

  Future<void> loadProfile() async {
    if (userId == null || userId!.isEmpty) {
      user = null;
      notifyListeners();
      return;
    }

    setLoading(true);
    setError(null);

    try {
      user = await firestoreService.getUserProfile(userId!);
      notifyListeners();
    } catch (error) {
      setError(mapErrorToMessage(error));
    } finally {
      setLoading(false);
    }
  }

  Future<bool> updateProfile({
    required String name,
    required String phone,
    required String address,
    String? photoUrl,
  }) async {
    if (userId == null || userId!.isEmpty) {
      return false;
    }

    setLoading(true);
    setError(null);

    try {
      final cleanedPhoto = photoUrl?.trim();
      final updatedUser = AppUser(
        uid: userId!,
        email: user?.email ?? authService.currentUser?.email ?? '',
        name: name.trim(),
        phone: phone.trim(),
        address: address.trim(),
        photoUrl: cleanedPhoto == null || cleanedPhoto.isEmpty
            ? null
            : cleanedPhoto,
        createdAt: user?.createdAt ?? DateTime.now(),
        addresses: user?.addresses ?? const <String>[],
      );

      await firestoreService.updateUserProfile(updatedUser);
      user = await firestoreService.getUserProfile(userId!);
      notifyListeners();
      return true;
    } catch (error) {
      setError(mapErrorToMessage(error));
      return false;
    } finally {
      setLoading(false);
    }
  }

  Future<bool> uploadProfileImage(File file) async {
    if (userId == null || userId!.isEmpty) {
      return false;
    }

    setLoading(true);
    setError(null);

    try {
      final downloadUrl = await storageService.uploadProfileImage(
        userId: userId!,
        file: file,
      );
      await firestoreService.updateUserField(userId!, {
        'photoUrl': downloadUrl,
      });
      user = await firestoreService.getUserProfile(userId!);
      notifyListeners();
      return true;
    } catch (error) {
      setError(mapErrorToMessage(error));
      return false;
    } finally {
      setLoading(false);
    }
  }

  Future<bool> addAddress(String address) async {
    final trimmed = address.trim();
    if (trimmed.isEmpty ||
        userId == null ||
        userId!.isEmpty ||
        user == null) {
      return false;
    }

    setLoading(true);
    setError(null);
    try {
      final updated = List<String>.from(user!.addresses);
      if (!updated.contains(trimmed)) {
        updated.add(trimmed);
      }
      final newUser = user!.copyWith(addresses: updated);
      await firestoreService.updateUserProfile(newUser);
      user = await firestoreService.getUserProfile(userId!);
      notifyListeners();
      return true;
    } catch (error) {
      setError(mapErrorToMessage(error));
      return false;
    } finally {
      setLoading(false);
    }
  }

  Future<bool> removeAddress(String address) async {
    if (userId == null || userId!.isEmpty || user == null) {
      return false;
    }

    setLoading(true);
    setError(null);
    try {
      final updated = List<String>.from(user!.addresses)..remove(address);
      final newUser = user!.copyWith(addresses: updated);
      await firestoreService.updateUserProfile(newUser);
      user = await firestoreService.getUserProfile(userId!);
      notifyListeners();
      return true;
    } catch (error) {
      setError(mapErrorToMessage(error));
      return false;
    } finally {
      setLoading(false);
    }
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    setLoading(true);
    setError(null);
    try {
      await authService.updatePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      return true;
    } catch (error) {
      setError(mapErrorToMessage(error));
      return false;
    } finally {
      setLoading(false);
    }
  }
}
