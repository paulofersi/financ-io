// Configuração Firebase — projeto financ-io
// Gerado/atualizado via FlutterFire CLI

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
      default:
        throw UnsupportedError('Plataforma não suportada.');
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyA155cjOHiw3FILU3bvXFz0iXRCDhRk12c',
    appId: '1:690888813239:android:ed147006beaf9309b0bb32',
    messagingSenderId: '690888813239',
    projectId: 'financ-io',
    storageBucket: 'financ-io.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyA8TCyT8HEHtEj46YD0CZjDLisTVorsvkU',
    appId: '1:690888813239:ios:e70e652ac2c75a54b0bb32',
    messagingSenderId: '690888813239',
    projectId: 'financ-io',
    storageBucket: 'financ-io.firebasestorage.app',
    androidClientId: '690888813239-8t4vc0ljjnq7ro06vak9t8plp5ma0d3i.apps.googleusercontent.com',
    iosBundleId: 'com.paulofersi.financio',
    iosClientId: '690888813239-cvsh658ftnijicqkm2l479nmjheofk1j.apps.googleusercontent.com',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCTdTlonAjta1xHoVcPzG7A9EWpAqPVaE8',
    appId: '1:690888813239:web:55519d5b6f23b1ddb0bb32',
    messagingSenderId: '690888813239',
    projectId: 'financ-io',
    authDomain: 'financ-io.firebaseapp.com',
    storageBucket: 'financ-io.firebasestorage.app',
    measurementId: 'G-YE5G1NGW4S',
  );

}