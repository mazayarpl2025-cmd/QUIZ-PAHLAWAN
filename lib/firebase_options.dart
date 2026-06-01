// File generated manually from Firebase project config.
// Project: pas-x-7f799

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
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for ios - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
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
    apiKey: 'AIzaSyDfT6lELIKRXzh7JQD3FZLXlz28HdOv-Ek',
    appId: '1:470267358214:web:86428d776fb7aeb778a787',
    messagingSenderId: '470267358214',
    projectId: 'pas-x-7f799',
    authDomain: 'pas-x-7f799.firebaseapp.com',
    storageBucket: 'pas-x-7f799.firebasestorage.app',
    measurementId: 'G-KBV07WTMCV',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDfT6lELIKRXzh7JQD3FZLXlz28HdOv-Ek',
    appId: '1:470267358214:android:86428d776fb7aeb778a787',
    messagingSenderId: '470267358214',
    projectId: 'pas-x-7f799',
    storageBucket: 'pas-x-7f799.firebasestorage.app',
  );
}
