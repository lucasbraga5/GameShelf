
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'DefaultFirebaseOptions have not been configured for web.',
      );
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
        throw UnsupportedError(
          'Firebase não foi configurado para esta plataforma.',
        );
      default:
        throw UnsupportedError(
          'Plataforma não suportada.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAClF6GtxELMpPAX0WI4W6C6Hivz3-zWWw',
    appId: '1:564672066478:android:7b9ffdc2fe9521b83c8e3f',
    messagingSenderId: '564672066478',
    projectId: 'mobile-6890c',
    storageBucket: 'mobile-6890c.firebasestorage.app',
  );
}
