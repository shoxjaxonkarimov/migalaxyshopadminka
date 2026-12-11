// File generated manually from Firebase console (web app: baraban-b501c).
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyC0s1Hmxx751uZjb2NUB3GuDdjPDu2YEwY',
    appId: '1:548875250243:web:b1dcaab712047d9d2c02f6',
    messagingSenderId: '548875250243',
    projectId: 'baraban-b501c',
    authDomain: 'baraban-b501c.firebaseapp.com',
    storageBucket: 'baraban-b501c.firebasestorage.app',
    measurementId: 'G-80PYVJ0EV8',
  );

  // Same project; replace appId with Android/iOS app IDs from Firebase Console when available.
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyC0s1Hmxx751uZjb2NUB3GuDdjPDu2YEwY',
    appId: '1:548875250243:web:b1dcaab712047d9d2c02f6',
    messagingSenderId: '548875250243',
    projectId: 'baraban-b501c',
    storageBucket: 'baraban-b501c.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyC0s1Hmxx751uZjb2NUB3GuDdjPDu2YEwY',
    appId: '1:548875250243:web:b1dcaab712047d9d2c02f6',
    messagingSenderId: '548875250243',
    projectId: 'baraban-b501c',
    storageBucket: 'baraban-b501c.firebasestorage.app',
    iosBundleId: 'com.example.migalaxyshopadminka',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyC0s1Hmxx751uZjb2NUB3GuDdjPDu2YEwY',
    appId: '1:548875250243:web:b1dcaab712047d9d2c02f6',
    messagingSenderId: '548875250243',
    projectId: 'baraban-b501c',
    storageBucket: 'baraban-b501c.firebasestorage.app',
    iosBundleId: 'com.example.migalaxyshopadminka',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyC0s1Hmxx751uZjb2NUB3GuDdjPDu2YEwY',
    appId: '1:548875250243:web:b1dcaab712047d9d2c02f6',
    messagingSenderId: '548875250243',
    projectId: 'baraban-b501c',
    storageBucket: 'baraban-b501c.firebasestorage.app',
    authDomain: 'baraban-b501c.firebaseapp.com',
    measurementId: 'G-80PYVJ0EV8',
  );
}
