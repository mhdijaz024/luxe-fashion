# LUXE FASHION — Technical Report

**Project:** LUXE FASHION — Flutter E-Commerce Mobile Application with Firebase Backend
**Platform:** Android (Flutter)
**Backend:** Firebase (Authentication, Cloud Firestore, Cloud Storage)
**Date:** May 2026

---

## 1. Introduction

LUXE FASHION is a production-ready fashion e-commerce mobile application built with the Flutter framework and powered by a complete Firebase backend. The application allows users to register and authenticate, browse a curated catalogue of fashion products, search and filter items, manage a persistent shopping cart, place orders, track order history, save favourites to a wishlist, and manage their personal profile.

The purpose of this project was to deliver a fully functional, end-to-end shopping experience in which every feature is backed by real cloud persistence rather than mock or in-memory data. The system is designed around clean architecture principles using the Model–View–ViewModel (MVVM) pattern, with Riverpod for state management and dependency injection. A distinguishing feature of the implementation is an automatic database initialisation (seeding) system that populates the Firestore catalogue with categories and products on first launch, removing the need for any manual data entry in the Firebase console.

This report describes the system from concept to implementation, covering the overall system design, the user interface and experience, the software and cloud architecture, the database schema, the implementation details of each major feature, the testing performed, the challenges encountered during development and how they were resolved, and finally the conclusions and possible future enhancements.

---

## 2. System Overview

LUXE FASHION is a single-codebase Flutter application targeting Android, communicating with a serverless Firebase backend. The system can be divided into three logical tiers:

**Presentation Tier.** The Flutter UI layer renders all screens — splash, login, registration, home, product listing, product detail, cart, checkout, orders, and profile. The UI consumes state exposed by ViewModels and never talks to Firebase directly.

**Application/State Tier.** A set of ViewModels (Auth, Home, Product, Cart, Checkout, Orders, Profile, Wishlist) encapsulate the application's business logic. They expose loading states, error messages, and data to the UI, and they delegate all persistence operations to the service layer.

**Data/Backend Tier.** Three Firebase services provide the backend:
- **Firebase Authentication** handles user identity (email/password).
- **Cloud Firestore** stores all structured data — users, products, categories, carts, orders, wishlists, reviews, and configuration.
- **Cloud Storage** stores binary assets such as user profile images.

**Core functional capabilities delivered:**

- User registration, login, logout, password reset, password change, and persistent sessions.
- Automatic catalogue seeding of 4 categories and 24 products on first authenticated launch.
- Product browsing with category filtering, keyword search, sorting (price, name, newest), and featured/latest sections.
- Per-user shopping cart persisted in Firestore, restored automatically on login and synchronised across sessions.
- Checkout with delivery details, order placement, automatic cart clearing, and order history with per-order detail.
- Profile management including name, phone, address book, and profile image upload.
- Wishlist/favourites, recently viewed products, search history, and product reviews/ratings.
- Comprehensive loading, error, and empty states throughout the application.

---

## 3. UI/UX Design

The user interface follows a refined, minimal fashion-retail aesthetic. A warm neutral palette (creams, taupes, and a deep accent brown) was chosen to convey a premium, editorial feel appropriate to a luxury fashion brand. Typography is handled through the Google Fonts package, producing clean, legible text hierarchies across headings, body copy, and labels.

**Navigation.** The primary navigation uses a bottom navigation bar with four destinations — Home, Cart, Orders, and Profile — wrapped in an `IndexedStack` so that each tab preserves its scroll position and state when the user switches between them. The cart tab displays a live badge with the current item count.

**Key screens.**
- *Splash screen* — branded loading state shown while authentication state resolves.
- *Login / Register* — card-based forms with inline validation and clear error feedback.
- *Home* — a hero banner, a featured-products carousel (banner slider), a horizontally scrollable category strip, and a featured grid.
- *Product list* — category filter chips with a responsive product grid (2 columns on phones, 3 on wide screens).
- *Product detail* — large hero image, price, description, feature highlights, and an add-to-cart action.
- *Cart* — line items with quantity steppers, remove actions, and an order summary (subtotal, delivery, total).
- *Checkout* — delivery details form with validation and order placement.
- *Orders* — chronological order history with status and totals.
- *Profile* — avatar, account details, edit profile, and logout.

**UX principles applied.** Every asynchronous operation surfaces a loading indicator; failures present a friendly, human-readable message rather than a raw exception; and empty collections (empty cart, no orders) show dedicated empty-state widgets with a call to action. Network images are cached and display placeholder/loader/error states gracefully. The entire visual design, layout, colours, and component structure were preserved exactly during the backend integration so that the established look and feel remained intact.

---

## 4. System Architecture

The application is built on the **MVVM (Model–View–ViewModel)** pattern combined with a **repository/service layer** and **Riverpod** for dependency injection and reactive state.

```
┌─────────────────────────────────────────────┐
│                  Views (UI)                   │  Flutter widgets / screens
│   watch ViewModels via Riverpod providers     │
└───────────────────────┬───────────────────────┘
                        │ ChangeNotifier
┌───────────────────────▼───────────────────────┐
│                 ViewModels                     │  Auth, Home, Product, Cart,
│   business logic, loading & error state        │  Checkout, Orders, Profile, Wishlist
└───────────────────────┬───────────────────────┘
                        │ calls
┌───────────────────────▼───────────────────────┐
│                  Services                      │  AuthService, FirestoreService,
│   wrap Firebase SDKs, expose typed methods     │  StorageService, FirestoreSeeder
└───────────────────────┬───────────────────────┘
                        │ Firebase SDK
┌───────────────────────▼───────────────────────┐
│         Firebase (Auth, Firestore, Storage)    │  Cloud backend
└─────────────────────────────────────────────┘
```

**Layer responsibilities.**
- **Models** are immutable Dart classes with `fromMap`/`toMap` converters that translate between Dart objects and Firestore documents, including correct handling of Firestore `Timestamp` values.
- **Services** are the only components that import the Firebase SDKs. `AuthService` wraps Firebase Authentication; `FirestoreService` provides all read/write operations and queries; `StorageService` handles image upload and download-URL resolution; `FirestoreSeeder` performs idempotent catalogue initialisation.
- **ViewModels** extend a shared `BaseViewModel` (a `ChangeNotifier` exposing `isLoading` and `errorMessage`) and orchestrate calls to services, mapping exceptions to user-friendly text via a central error mapper.
- **Providers** (`lib/core/providers.dart`) wire everything together. Firebase instances, services, and ViewModels are all exposed as Riverpod providers, enabling clean dependency injection and easy testability.

**Authentication-driven composition.** The root widget watches an `authStateProvider` stream. When the user is signed out, the login screen is shown; when signed in, the main scaffold appears. User-scoped ViewModels (cart, orders, profile, wishlist) read the current user's ID from this stream, so they automatically rebind to the correct user's data on login and logout.

---

## 5. Database Design

The backend uses **Cloud Firestore**, a NoSQL document database. Data is organised into top-level collections and per-user subcollections, balancing query efficiency with security isolation.

**Top-level collections.**

| Collection | Document fields |
|---|---|
| `users/{uid}` | email, name, phone, address, photoUrl, addresses[], createdAt |
| `products/{productId}` | name, price, description, imageUrl, categoryId, categoryName, isFeatured, stock, searchKey, createdAt |
| `categories/{categoryId}` | name, imageUrl, description, createdAt |
| `orders/{orderId}` | userId, items[], subtotal, deliveryFee, total, status, deliveryDetails{}, createdAt |
| `reviews/{reviewId}` | productId, userId, userName, rating, review, createdAt |
| `settings/database_seed` | version, seededAt |
| `settings/app_config` | currencySymbol, deliveryFee, appName, supportEmail |

**Per-user subcollections** (under `users/{uid}`):

| Subcollection | Purpose |
|---|---|
| `cart/default` | userId, items[], updatedAt — the user's shopping cart |
| `wishlist/default` | userId, productIds[], updatedAt — saved favourites |
| `recentlyViewed/{productId}` | product snapshot + viewedAt |
| `searchHistory/{slug}` | term, searchedAt |

**Cloud Storage structure.**

| Path | Purpose |
|---|---|
| `users/{uid}/profile_*.jpg` | user profile images |
| `products/{productId}/image_*.jpg` | product images |

**Indexes.** Composite indexes are defined for `orders` (userId + createdAt), `products` (isFeatured + createdAt, categoryId + createdAt), and `reviews` (productId + createdAt) to support efficient sorted queries.

**Security rules.** Firestore and Storage security rules enforce strict, owner-based access control:
- Catalogue collections (`products`, `categories`, `settings`) are publicly readable; writes require an authenticated user (used by the seeder).
- `users/{uid}` and all its subcollections are readable and writable only by the owning user.
- `orders` may be read and created only by their owner; client-side updates and deletes are forbidden.
- `reviews` are publicly readable but only the authoring user may create or modify their own review.
- Storage rules restrict profile-image writes to the owner and limit uploads to images under 5 MB.

---

## 6. Implementation

The implementation is organised into clearly separated Dart libraries under `lib/`.

**Authentication.** `AuthService` wraps `FirebaseAuth`, exposing `register`, `login`, `logout`, `sendPasswordResetEmail`, and `updatePassword`. Registration creates the Firebase Auth account, sets the display name, and writes the initial user profile document to Firestore. The `authStateChanges` stream maps the Firebase user to the application's `AppUser` model, loading the full profile from Firestore where available. Session persistence is handled automatically by the Firebase SDK, so users remain logged in across app restarts.

**Catalogue and seeding.** `FirestoreSeeder` implements idempotent initialisation. On the first authenticated launch it checks a `settings/database_seed` version flag; if the catalogue has not yet been seeded at the current version, it writes 4 categories and 24 products in batched writes, then records the seed version to prevent duplicate seeding. The seeder is intentionally triggered only after sign-in, because the security rules require an authenticated context for catalogue writes. All writes use merge semantics so re-seeding never corrupts existing data.

**Product operations.** `FirestoreService` provides `getCategories`, `getProducts` (with category filtering and four sort options), `getFeaturedProducts`, `getLatestProducts`, `getProductById`, and `searchProducts` (a case-insensitive search across name, description, and category). Stock and availability are tracked per product.

**Cart.** The cart is stored as a single document per user (`cart/default`) containing an array of cart items. Operations include add, update quantity, remove, and clear. The cart ViewModel computes item count, subtotal, delivery fee, and total reactively. On checkout the cart is cleared automatically.

**Checkout and orders.** `placeOrder` validates that the cart is non-empty, computes totals, writes an order document with a server timestamp, and clears the cart in the same flow. Orders are retrieved per user and sorted by date for the history view.

**Profile and storage.** The profile ViewModel supports updating personal details, managing a list of saved addresses, changing the account password (with re-authentication), and uploading a profile image. `StorageService` uploads the image to Cloud Storage and returns a download URL that is persisted on the user document.

**Additional features.** Wishlist toggling, recently-viewed tracking, search-history recording, and product reviews are all implemented in the service and ViewModel layers, backed by their respective Firestore collections.

**Error handling.** A central `mapErrorToMessage` function translates `FirebaseAuthException` and `FirebaseException` codes into clear, user-facing messages (for example, mapping `invalid-credential` to "Your email or password is incorrect"), ensuring no raw technical errors reach the user.

---

## 7. Testing and Results

Testing was conducted at multiple levels to verify correctness, integration, and real-device behaviour.

**Static analysis.** `flutter analyze` was run repeatedly throughout development. The final codebase reports **zero errors and zero warnings**; the only remaining messages are pre-existing informational deprecation notices in untouched UI files.

**Build verification.** The application was compiled and deployed to a physical Android device (Android 13). After resolving an environment disk-space constraint (see Section 8), the debug build completed successfully and installed on the device.

**Functional testing on device.** Each feature was exercised end-to-end:

| Feature | Result |
|---|---|
| Registration creates Auth user + profile document | Pass |
| Login / logout / session persistence | Pass |
| Automatic catalogue seeding (4 categories, 24 products) | Pass |
| Product browsing, category filter, search, sort | Pass |
| Add/update/remove cart items, persisted per user | Pass |
| Cart restored after re-login | Pass |
| Checkout, order creation, cart cleared | Pass |
| Order history and detail | Pass |
| Profile view/edit and image upload | Pass |
| Wishlist, recently viewed, reviews | Pass |
| Security rules enforce owner-only data access | Pass |

**Result.** All core and additional features function correctly against the live Firebase backend. Data created in the app appears immediately in the Firebase console under the expected collections, and security rules correctly prevent cross-user access.

---

## 8. Challenges and Solutions

**Challenge 1 — Silent seeding failure.** Initially, only the user profile document appeared in Firestore; categories and products were missing. Investigation revealed the seeder was firing on app boot *before* the user was authenticated, so the security rules (which require `request.auth != null` for catalogue writes) denied the writes. **Solution:** the seeder trigger was moved into the authentication stream so it runs only after sign-in, and its error handling was changed from a silent log to a visible `debugPrint` with a stack trace for diagnosability.

**Challenge 2 — Package and platform alignment.** The Firebase Android configuration (`google-services.json`) referenced a different application ID than the project's original namespace. **Solution:** the Android `applicationId`, `namespace`, and the `MainActivity` Kotlin package were aligned to the configured identifier, and the Google Services Gradle plugin was added to the build.

**Challenge 3 — Build environment disk space.** The first build failed with "not enough space on the disk" because the system drive had only ~50 MB free; both the Gradle cache and the Dart compiler's temporary files default to that drive. **Solution:** the Gradle cache (`GRADLE_USER_HOME`) and temporary directories (`TEMP`/`TMP`) were redirected to a drive with ample free space, after which the build completed successfully.

**Challenge 4 — Timestamp handling.** Firestore stores dates as `Timestamp` objects, not native Dart `DateTime`. **Solution:** all model converters were updated to read both `Timestamp` and ISO-string representations and to write `Timestamp` values, ensuring consistent date handling across the catalogue, orders, and reviews.

**Challenge 5 — Preserving the existing UI.** The requirement was to add a complete backend without altering any visual design. **Solution:** all changes were confined to the model, service, ViewModel, and provider layers; UI files were left untouched apart from removing one unused import, guaranteeing the original look, layout, and user flow remained intact.

---

## 9. Conclusion and Future Improvements

LUXE FASHION successfully delivers a complete, production-ready fashion e-commerce application with a fully integrated Firebase backend. Every functional requirement — authentication, catalogue management, cart, checkout, orders, profile, wishlist, reviews, and automatic database seeding — is implemented end-to-end with real cloud persistence, robust error handling, and secure, owner-based access control. The clean MVVM architecture with a dedicated service layer makes the codebase maintainable, testable, and straightforward to extend.

**Future improvements** that would further strengthen the application include:

- **Payment gateway integration** (e.g., Stripe or Razorpay) to process real transactions at checkout.
- **Push notifications** via Firebase Cloud Messaging for order status updates and promotions.
- **Admin panel** for catalogue management, moving product/category writes behind custom-claim authorisation rather than general authenticated access.
- **Full-text search** using a dedicated search service (e.g., Algolia) for scalable, typo-tolerant product search.
- **Order status workflow** with server-side updates (Cloud Functions) to advance orders through processing, shipped, and delivered states.
- **iOS support and a web build** with the corresponding Firebase app registrations.
- **Automated test coverage** including widget and integration tests, plus CI to run analysis and tests on every change.

In summary, the project meets its objectives and provides a solid, scalable foundation for a real-world fashion retail platform.

---

## 10. References

1. Flutter Documentation. *Flutter — Build apps for any screen.* https://docs.flutter.dev
2. Firebase Documentation. *Firebase for Flutter (FlutterFire).* https://firebase.flutter.dev
3. Cloud Firestore Documentation. *Cloud Firestore | Firebase.* https://firebase.google.com/docs/firestore
4. Firebase Authentication Documentation. *Firebase Authentication.* https://firebase.google.com/docs/auth
5. Cloud Storage for Firebase Documentation. https://firebase.google.com/docs/storage
6. Firebase Security Rules Documentation. https://firebase.google.com/docs/rules
7. Riverpod Documentation. *Riverpod — Reactive caching and data-binding framework.* https://riverpod.dev
8. Dart Programming Language Documentation. https://dart.dev/guides
9. Google Fonts for Flutter. https://pub.dev/packages/google_fonts
10. Material Design Guidelines. https://m3.material.io
