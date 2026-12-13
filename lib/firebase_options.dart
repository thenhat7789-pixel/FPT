// File generated manually from Firebase Web configuration for fpt-project-ba35b.
// Run `flutterfire configure --project=fpt-project-ba35b` later to add Android/iOS/Windows options.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for ios - '
          'run `flutterfire configure --project=fpt-project-ba35b` to add iOS.',
        );
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyANCK3PBTo2iWnCKUWdnItieFq0e5b7JO0',
    appId: '1:723499109550:web:72deb2cd1260ae5530f13f',
    messagingSenderId: '723499109550',
    projectId: 'fpt-project-ba35b',
    authDomain: 'fpt-project-ba35b.firebaseapp.com',
    storageBucket: 'fpt-project-ba35b.firebasestorage.app',
    measurementId: 'G-XL51SSYGTP',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDlLM6c-4cYKmE__PV8y8CsAaAq1mrD3v8',
    appId: '1:723499109550:android:b7b8aed3cdf851eb30f13f',
    messagingSenderId: '723499109550',
    projectId: 'fpt-project-ba35b',
    storageBucket: 'fpt-project-ba35b.firebasestorage.app',
  );
}
