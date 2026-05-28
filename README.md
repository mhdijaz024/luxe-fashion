# LUXE FASHION

Production-ready Flutter fashion store backed by Firebase Authentication, Cloud Firestore, and Firebase Storage.

## Features

- Email/password authentication (sign up, sign in, sign out, password reset, password change, session persistence)
- Auto-seeded product catalog: categories and 24 products created in Firestore on first authenticated launch
- Browse, filter by category, search, sort (price, name, newest), featured and latest sections
- Cart persisted per-user in Firestore (add/remove/qty, restore on next login, sync across sessions)
- Checkout with delivery details, order placement, order history, per-order detail
- Profile management (name, phone, address book, profile image upload to Firebase Storage)
- Wishlist / favorites, recently viewed products, search history
- Reviews and ratings per product
- Secure Firestore and Storage rules — users can only read/write their own data

## Architecture

```
lib/
  core/
    constants/      # app constants
    providers.dart  # Riverpod providers (Firebase + ViewModels)
    theme/          # colors + theme
    utils/          # error mapping, formatters
  models/           # Firestore-aware data models
  services/
    auth_service.dart       # Firebase Auth wrapper
    firestore_service.dart  # All Firestore CRUD + queries
    firestore_seeder.dart   # Idempotent catalog seeder
    storage_service.dart    # Firebase Storage uploads/downloads
  viewmodels/       # ChangeNotifier ViewModels (MVVM)
  views/            # Screens (auth, home, products, cart, checkout, orders, profile)
  widgets/          # Reusable UI components
  firebase_options.dart     # Platform-specific Firebase config
  main.dart                 # Firebase.initializeApp + runApp
```

## Firebase setup (one-time)

Project `luxe-fashion-7c825` is configured. In the Firebase Console:

1. **Authentication → Sign-in method**: enable **Email/Password**.
2. **Firestore Database**: create database (production mode).
3. **Storage**: enable (production mode).
4. Deploy security rules and indexes:
   ```bash
   firebase login
   firebase use luxe-fashion-7c825
   firebase deploy --only firestore:rules,firestore:indexes,storage
   ```
   Or paste `firestore.rules` and `storage.rules` into the Console's Rules tabs manually.

The seeder runs automatically on the first authenticated launch — no manual document creation needed.

## Run

```bash
flutter pub get
flutter run -d <device-id>
```

On Windows with limited C: space, redirect Gradle and temp dirs:
```powershell
$env:GRADLE_USER_HOME = "D:\.gradle"
$env:TEMP = "D:\temp"
$env:TMP  = "D:\temp"
flutter run
```

## Firestore collections

| Collection | Purpose |
|---|---|
| `users/{uid}` | profile, addresses, phone, photoUrl |
| `users/{uid}/cart/default` | per-user cart |
| `users/{uid}/wishlist/default` | per-user wishlist |
| `users/{uid}/recentlyViewed/{productId}` | recently viewed |
| `users/{uid}/searchHistory/{slug}` | search history |
| `categories/{categoryId}` | catalog categories |
| `products/{productId}` | catalog products |
| `orders/{orderId}` | placed orders |
| `reviews/{reviewId}` | product reviews |
| `settings/database_seed` | seed version flag |
| `settings/app_config` | global app config |

## Storage paths

| Path | Purpose |
|---|---|
| `users/{uid}/profile_*.jpg` | user profile images |
| `products/{productId}/image_*.jpg` | product images |

## Dependencies

```yaml
flutter_riverpod, cached_network_image, carousel_slider, google_fonts, intl
firebase_core, firebase_auth, cloud_firestore, firebase_storage, image_picker
```
