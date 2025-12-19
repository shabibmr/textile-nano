import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'firebase_config.dart';

/// Initialize Firebase for all platforms
class FirebaseInitializer {
  static Future<void> initialize() async {
    if (kIsWeb) {
      // Web configuration
      await Firebase.initializeApp(
        options: FirebaseOptions(
          apiKey: FirebaseConfig.apiKey,
          authDomain: FirebaseConfig.authDomain,
          projectId: FirebaseConfig.projectId,
          storageBucket: FirebaseConfig.storageBucket,
          messagingSenderId: FirebaseConfig.messagingSenderId,
          appId: FirebaseConfig.appId,
          measurementId: FirebaseConfig.measurementId,
        ),
      );
    } else {
      // Mobile (uses google-services.json / GoogleService-Info.plist)
      await Firebase.initializeApp();
    }
  }
}
