// Importiert nur den Typ FirebaseOptions aus firebase_core
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
// Importiert Infos über Plattform/Zielsystem (Android oder iOS)
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

// Klasse bündelt die Firebase Konfiguration für die verschiedenen Plattformen
class DefaultFirebaseOptions {
  // Liefert je nach aktueller Plattform (Android/iOS) die passenden Optionen zurück
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      // Für Web wurde hier nichts konfiguriert, also klarer Fehlerhinweis
      throw UnsupportedError(
        'DefaultFirebaseOptions have not been configured for web - '
            'you can reconfigure this by running the FlutterFire CLI again.',
      );
    }
    // Prüft auf welcher Plattform die App läuft und wählt die passende config
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android; // Android-Konfiguration
      case TargetPlatform.iOS:
        return ios; // iOS-Konfiguration
      case TargetPlatform.macOS:
      // Für macOS wurde nichts eingerichtet – Hinweis ausgeben
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos - '
              'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.windows:
      // Gleiches Spiel für Windows
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
              'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.linux:
      // Und für Linux auch
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
              'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
      // falls eine unbekannte Plattform auftaucht
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  // Feste Firebase Konfiguration für Android (aus der Firebase Console generiert)
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBgW5A70NgVK4JFjfedjEeWlND05MfAXvY',
    appId: '1:69907205466:android:fc138ff97bcfeaad623763',
    messagingSenderId: '69907205466',
    projectId: 'autogarant4',
    storageBucket: 'autogarant4.firebasestorage.app',
  );

  // Feste Firebase-Konfiguration für iOS (ebenfalls aus Firebase generiert)
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBDM5GO1uXu-YMtP8_Tmto-hFdLAvj4jN4',
    appId: '1:69907205466:ios:0179f391dc516011623763',
    messagingSenderId: '69907205466',
    projectId: 'autogarant4',
    storageBucket: 'autogarant4.firebasestorage.app',
    iosBundleId: 'com.example.autoGarant4', // muss zum iOS-Bundle der App passen
  );
}
