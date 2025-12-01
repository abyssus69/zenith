import 'package:firebase_core/firebase_core.dart' as firebase_core;

// Configuración de Firebase para Zenith
class FirebaseConfig {
  static const String apiKey = "AIzaSyB_TMxtqLRpmmTTaGB8nJH81NqHhnOzzv0";
  static const String authDomain = "zenith-transporte-dev-238d1.firebaseapp.com";
  static const String projectId = "zenith-transporte-dev-238d1";
  static const String storageBucket = "zenith-transporte-dev-238d1.firebasestorage.app";
  static const String messagingSenderId = "991385471766";
  static const String appId = "1:991385471766:web:beb27e3e8ddc640bdb1e37";
  static const String measurementId = "G-L8RSF7B8TE";
}

// Firebase Options para diferentes plataformas
class DefaultFirebaseOptions {
  static firebase_core.FirebaseOptions get currentPlatform {
    return const firebase_core.FirebaseOptions(
      apiKey: FirebaseConfig.apiKey,
      appId: FirebaseConfig.appId,
      messagingSenderId: FirebaseConfig.messagingSenderId,
      projectId: FirebaseConfig.projectId,
      authDomain: FirebaseConfig.authDomain,
      storageBucket: FirebaseConfig.storageBucket,
      measurementId: FirebaseConfig.measurementId,
    );
  }
}