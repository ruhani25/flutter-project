// lib/firebase_options.dart
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {


      throw UnsupportedError(
        'Web platform is not configured for Firebase (no Web app in this project).',
      );
    } else if (defaultTargetPlatform == TargetPlatform.android) {

      return const FirebaseOptions(
        apiKey:
        'AIzaSyAWJVFDTuxYDt1U3zbFDrWxVpT9_-jfIIM',
        appId: '1:182215611261:android:1f3d0e8f5289b9a87c7214',
        messagingSenderId: '182215611261',
        projectId: 'lu-campus-wallet-2a5a0',
        storageBucket: 'lu-campus-wallet-2a5a0.appspot.com',
      );
    } else if (defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS) {

      throw UnsupportedError(
        'iOS/macOS is not configured for Firebase in this project.',
      );
    } else {
      throw UnsupportedError(
        '🔥 FirebaseOptions not configured for this platform.',
      );
    }
  }
}
