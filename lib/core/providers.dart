import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show ChangeNotifierProvider;

import '../models/app_user.dart';
import '../services/auth_service.dart';
import '../services/firestore_seeder.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';
import '../viewmodels/auth_view_model.dart';
import '../viewmodels/cart_view_model.dart';
import '../viewmodels/checkout_view_model.dart';
import '../viewmodels/home_view_model.dart';
import '../viewmodels/orders_view_model.dart';
import '../viewmodels/product_view_model.dart';
import '../viewmodels/profile_view_model.dart';
import '../viewmodels/wishlist_view_model.dart';

final firebaseFirestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

final firebaseAuthProvider = Provider<FirebaseAuth>((ref) {
  return FirebaseAuth.instance;
});

final firebaseStorageProvider = Provider<FirebaseStorage>((ref) {
  return FirebaseStorage.instance;
});

final firestoreServiceProvider = Provider<FirestoreService>((ref) {
  return FirestoreService(firestore: ref.watch(firebaseFirestoreProvider));
});

final firestoreSeederProvider = Provider<FirestoreSeeder>((ref) {
  return FirestoreSeeder(firestore: ref.watch(firebaseFirestoreProvider));
});

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService(
    firebaseAuth: ref.watch(firebaseAuthProvider),
    firestoreService: ref.watch(firestoreServiceProvider),
  );
});

final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService(storage: ref.watch(firebaseStorageProvider));
});

final authStateProvider = StreamProvider<AppUser?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges.map((user) {
    // Seeder needs an authenticated context (security rules require
    // request.auth != null for catalog/settings writes), so we trigger it
    // only after the user signs in. It's idempotent and self-skips after
    // first successful run.
    if (user != null) {
      Future<void>.microtask(
        () => ref.read(firestoreSeederProvider).initializeIfNeeded(),
      );
    }
    return user;
  });
});

final resolvedImageUrlProvider =
    FutureProvider.family<String, String>((ref, source) async {
  return ref.watch(storageServiceProvider).resolveImageUrl(source);
});

final authViewModelProvider = ChangeNotifierProvider<AuthViewModel>((ref) {
  return AuthViewModel(
    authService: ref.watch(authServiceProvider),
    firestoreService: ref.watch(firestoreServiceProvider),
  );
});

final homeViewModelProvider = ChangeNotifierProvider<HomeViewModel>((ref) {
  final viewModel = HomeViewModel(
    firestoreService: ref.watch(firestoreServiceProvider),
  );
  Future<void>.microtask(viewModel.initialize);
  return viewModel;
});

final productViewModelProvider =
    ChangeNotifierProvider.autoDispose.family<ProductViewModel, String?>(
  (ref, categoryId) {
    final viewModel = ProductViewModel(
      firestoreService: ref.watch(firestoreServiceProvider),
      initialCategoryId: categoryId,
    );
    Future<void>.microtask(viewModel.initialize);
    return viewModel;
  },
);

final cartViewModelProvider = ChangeNotifierProvider<CartViewModel>((ref) {
  final userId = ref.watch(authStateProvider).value?.uid;
  final viewModel = CartViewModel(
    firestoreService: ref.watch(firestoreServiceProvider),
    userId: userId,
  );
  Future<void>.microtask(viewModel.initialize);
  return viewModel;
});

final ordersViewModelProvider = ChangeNotifierProvider<OrdersViewModel>((ref) {
  final userId = ref.watch(authStateProvider).value?.uid;
  final viewModel = OrdersViewModel(
    firestoreService: ref.watch(firestoreServiceProvider),
    userId: userId,
  );
  Future<void>.microtask(viewModel.initialize);
  return viewModel;
});

final checkoutViewModelProvider =
    ChangeNotifierProvider<CheckoutViewModel>((ref) {
  final userId = ref.watch(authStateProvider).value?.uid;
  return CheckoutViewModel(
    firestoreService: ref.watch(firestoreServiceProvider),
    userId: userId,
  );
});

final profileViewModelProvider = ChangeNotifierProvider<ProfileViewModel>((ref) {
  final userId = ref.watch(authStateProvider).value?.uid;
  final viewModel = ProfileViewModel(
    firestoreService: ref.watch(firestoreServiceProvider),
    authService: ref.watch(authServiceProvider),
    storageService: ref.watch(storageServiceProvider),
    userId: userId,
  );
  Future<void>.microtask(viewModel.initialize);
  return viewModel;
});

final wishlistViewModelProvider =
    ChangeNotifierProvider<WishlistViewModel>((ref) {
  final userId = ref.watch(authStateProvider).value?.uid;
  final viewModel = WishlistViewModel(
    firestoreService: ref.watch(firestoreServiceProvider),
    userId: userId,
  );
  Future<void>.microtask(viewModel.initialize);
  return viewModel;
});
