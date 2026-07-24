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
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBRsmIXrR9_UdvjJqp6kCKxg-wXPpyO-Uk',
    appId: '1:724701601622:web:5df98467da44303d7000f7',
    messagingSenderId: '724701601622',
    projectId: 'prm393-project2',
    authDomain: 'prm393-project2.firebaseapp.com',
    storageBucket: 'prm393-project2.firebasestorage.app',
    databaseURL: 'https://prm393-project2-default-rtdb.firebaseio.com',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBRsmIXrR9_UdvjJqp6kCKxg-wXPpyO-Uk',
    appId: '1:724701601622:android:5df98467da44303d7000f7',
    messagingSenderId: '724701601622',
    projectId: 'prm393-project2',
    storageBucket: 'prm393-project2.firebasestorage.app',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'dummy-api-key',
    appId: '1:1234567890:ios:1234567890',
    messagingSenderId: '1234567890',
    projectId: 'dummy-project',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'dummy-api-key',
    appId: '1:1234567890:macos:1234567890',
    messagingSenderId: '1234567890',
    projectId: 'dummy-project',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'dummy-api-key',
    appId: '1:1234567890:windows:1234567890',
    messagingSenderId: '1234567890',
    projectId: 'dummy-project',
  );
}
