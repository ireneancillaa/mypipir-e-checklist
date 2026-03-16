import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'DefaultFirebaseOptions are not configured for web yet.',
      );
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCDJX0NxLEWpeelEDLKG5BltYixlmYJVO4',
    appId: '1:965718856851:android:801cbb01da6df44d882966',
    messagingSenderId: '965718856851',
    projectId: 'mypi-e-checklist-auth',
    storageBucket: 'mypi-e-checklist-auth.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDeinQ53NK-5VlDY5LsAGWTgHKNdcXyAUk',
    appId: '1:965718856851:ios:47c157448e450d02882966',
    messagingSenderId: '965718856851',
    projectId: 'mypi-e-checklist-auth',
    storageBucket: 'mypi-e-checklist-auth.firebasestorage.app',
    iosBundleId: 'id.co.cp.mypi-e-checklist',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyDeinQ53NK-5VlDY5LsAGWTgHKNdcXyAUk',
    appId: '1:965718856851:ios:47c157448e450d02882966',
    messagingSenderId: '965718856851',
    projectId: 'mypi-e-checklist-auth',
    storageBucket: 'mypi-e-checklist-auth.firebasestorage.app',
    iosBundleId: 'id.co.cp.mypi-e-checklist',
  );
}
