import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
///
/// Example:
/// ```dart
/// import 'firebase_options.dart';
/// // ...
/// await Firebase.initializeApp(
///   options: DefaultFirebaseOptions.currentPlatform,
/// );
/// ```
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
    apiKey: 'AIzaSyDsXzueVfnW8VHhGa-RK3ks0XsKsLEmvbA',
    appId: '1:581079387336:web:be6817b7286c4e1eec69fd',
    messagingSenderId: '581079387336',
    projectId: 'virtuheritage-4cbd9',
    authDomain: 'virtuheritage-4cbd9.firebaseapp.com',
    storageBucket: 'virtuheritage-4cbd9.firebasestorage.app',
    measurementId: 'G-8ERXREY315',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBw8fZ6d3kJ9mL2nO4pQ5rS6tU7vW8xY9z',
    appId: '1:581079387336:android:abc123def456ghi789jk',
    messagingSenderId: '581079387336',
    projectId: 'virtuheritage-4cbd9',
    databaseURL: 'https://virtuheritage-4cbd9.firebaseio.com',
    storageBucket: 'virtuheritage-4cbd9.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBw8fZ6d3kJ9mL2nO4pQ5rS6tU7vW8xY9z',
    appId: '1:581079387336:ios:abc123def456ghi789jkl',
    messagingSenderId: '581079387336',
    projectId: 'virtuheritage-4cbd9',
    databaseURL: 'https://virtuheritage-4cbd9.firebaseio.com',
    storageBucket: 'virtuheritage-4cbd9.appspot.com',
    iosBundleId: 'com.example.todo',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyBw8fZ6d3kJ9mL2nO4pQ5rS6tU7vW8xY9z',
    appId: '1:581079387336:macos:abc123def456ghi789jkl',
    messagingSenderId: '581079387336',
    projectId: 'virtuheritage-4cbd9',
    databaseURL: 'https://virtuheritage-4cbd9.firebaseio.com',
    storageBucket: 'virtuheritage-4cbd9.appspot.com',
    iosBundleId: 'com.example.todo',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyBw8fZ6d3kJ9mL2nO4pQ5rS6tU7vW8xY9z',
    appId: '1:581079387336:windows:abc123def456ghi789jk',
    messagingSenderId: '581079387336',
    projectId: 'virtuheritage-4cbd9',
    databaseURL: 'https://virtuheritage-4cbd9.firebaseio.com',
    storageBucket: 'virtuheritage-4cbd9.appspot.com',
  );
}
