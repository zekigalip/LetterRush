// PLACEHOLDER — bu dosya `flutterfire configure` komutuyla otomatik üretilmelidir.
//
// Kurulum:
//   1) npm i -g firebase-tools && firebase login
//   2) dart pub global activate flutterfire_cli
//   3) Proje kökünde:  flutterfire configure
//
// Komut bu dosyanın üzerine gerçek anahtarlarla yazacaktır.
// Şu anki placeholder değerlerle uygulama açılır ama bir kurulum
// uyarı ekranı gösterir (bkz. main.dart -> isFirebaseConfigured).

import 'package:firebase_core/firebase_core.dart'
    show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        return ios;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDDvYHUfh5EXIBtWnPTof95u1Oso8HwA9U',
    appId: '1:499525642003:web:c86186be953055bb039ce6',
    messagingSenderId: '499525642003',
    projectId: 'hbs-oyun-7098',
    authDomain: 'hbs-oyun-7098.firebaseapp.com',
    storageBucket: 'hbs-oyun-7098.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDaKSL875_6KNqyoXAOK4j0BeoJtKipuJw',
    appId: '1:499525642003:android:4048f1e83a5b13ff039ce6',
    messagingSenderId: '499525642003',
    projectId: 'hbs-oyun-7098',
    storageBucket: 'hbs-oyun-7098.firebasestorage.app',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBMev28dBkoaao_kcAbfTxj5OJryrkHbBc',
    appId: '1:499525642003:ios:0fef04ef1fa45c18039ce6',
    messagingSenderId: '499525642003',
    projectId: 'hbs-oyun-7098',
    storageBucket: 'hbs-oyun-7098.firebasestorage.app',
    iosBundleId: 'com.zeki.hayvanBitkiSehir',
  );
}
