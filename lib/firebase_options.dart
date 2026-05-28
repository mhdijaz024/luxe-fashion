// File generated for the LUXE FASHION Firebase backend.
// Values mirror the android/app/google-services.json configuration.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  const DefaultFirebaseOptions._();

  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return _web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return _android;
      case TargetPlatform.iOS:
        return _ios;
      case TargetPlatform.macOS:
        return _macos;
      case TargetPlatform.windows:
      case TargetPlatform.linux:
      case TargetPlatform.fuchsia:
        return _android;
    }
  }

  static const FirebaseOptions _android = FirebaseOptions(
    apiKey: 'AIzaSyATtGpwnCuG4soMb04SI7fJBMrI6XRgrb0',
    appId: '1:136881515254:android:bf5726c0f8841fbe785ad7',
    messagingSenderId: '136881515254',
    projectId: 'luxe-fashion-7c825',
    storageBucket: 'luxe-fashion-7c825.firebasestorage.app',
  );

  static const FirebaseOptions _ios = FirebaseOptions(
    apiKey: 'AIzaSyATtGpwnCuG4soMb04SI7fJBMrI6XRgrb0',
    appId: '1:136881515254:ios:bf5726c0f8841fbe785ad7',
    messagingSenderId: '136881515254',
    projectId: 'luxe-fashion-7c825',
    storageBucket: 'luxe-fashion-7c825.firebasestorage.app',
    iosBundleId: 'com.ijas.luxefashion',
  );

  static const FirebaseOptions _macos = FirebaseOptions(
    apiKey: 'AIzaSyATtGpwnCuG4soMb04SI7fJBMrI6XRgrb0',
    appId: '1:136881515254:ios:bf5726c0f8841fbe785ad7',
    messagingSenderId: '136881515254',
    projectId: 'luxe-fashion-7c825',
    storageBucket: 'luxe-fashion-7c825.firebasestorage.app',
    iosBundleId: 'com.ijas.luxefashion',
  );

  static const FirebaseOptions _web = FirebaseOptions(
    apiKey: 'AIzaSyATtGpwnCuG4soMb04SI7fJBMrI6XRgrb0',
    appId: '1:136881515254:web:bf5726c0f8841fbe785ad7',
    messagingSenderId: '136881515254',
    projectId: 'luxe-fashion-7c825',
    storageBucket: 'luxe-fashion-7c825.firebasestorage.app',
  );
}
