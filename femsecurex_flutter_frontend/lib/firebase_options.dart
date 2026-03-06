// Generated for Firebase project femx-68df8 (com.fem.femsecurex)
// Replace with `flutterfire configure` if you add iOS/Web.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError('Web is not supported. Use FlutterFire configure for web.');
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        throw UnsupportedError('iOS not configured. Run: flutterfire configure');
      case TargetPlatform.macOS:
        throw UnsupportedError('macOS not configured.');
      case TargetPlatform.windows:
        throw UnsupportedError('Windows not configured.');
      case TargetPlatform.linux:
        throw UnsupportedError('Linux not configured.');
      default:
        throw UnsupportedError('Platform not supported.');
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCPzpwc_uDil3VvtyUn2ig-_sW_W4md8uU',
    appId: '1:2012108626:android:43f60edb55234d20b50c8b',
    messagingSenderId: '2012108626',
    projectId: 'femx-68df8',
    storageBucket: 'femx-68df8.firebasestorage.app',
  );
}
