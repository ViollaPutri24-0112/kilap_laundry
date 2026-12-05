// =====================================================================
//  SAMBUNGAN KE FIREBASE
//  Isi bagian ISI_... dengan data dari Firebase Console.
//  (Kalau nanti kamu menjalankan `flutterfire configure`, file ini
//   akan ditimpa otomatis dan itu tidak apa-apa.)
// =====================================================================

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform => kIsWeb ? web : android;

  // 1) WEB (untuk `flutter run -d chrome`)
  //    Firebase Console → ikon roda gigi → Project settings → Your apps
  //    → aplikasi Web (</>) → bagian "SDK setup and configuration" → Config.
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCAmZjRkEClUdoDRmjZUAQ_a6TusgkLaOs',
    authDomain: 'kilap-56bc7.firebaseapp.com',
    projectId: 'kilap-56bc7',
    storageBucket: 'kilap-56bc7.firebasestorage.app',
    messagingSenderId: '314476430632',
    appId: '1:314476430632:web:52cd07637c40a2cec97c1d',
  );

  // 2) ANDROID (untuk HP / APK)
  //    Project settings → Add app → Android → package name: com.kilap.kilap
  //    → download google-services.json, lalu salin dari file itu:
  //      apiKey = "current_key",  appId = "mobilesdk_app_id"
  //    projectId, storageBucket, messagingSenderId sama dengan bagian web.
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBTwbIHBXMjW1BWTpbKIPwymmyLbkKdqkU',
    appId: '1:314476430632:android:5b99fcdc79c73863c97c1d',
    projectId: 'kilap-56bc7',
    storageBucket: 'kilap-56bc7.firebasestorage.app',
    messagingSenderId: '314476430632',
  );
}
