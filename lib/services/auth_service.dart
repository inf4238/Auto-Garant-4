import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Registrierung (inkl. Nutzerobjekt in Firestore anlegen)
  Future<AppUser?> register({required String username, required String email, required String password}) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      final user = credential.user;
      if (user != null) {
        final appUser = AppUser(
          id: user.uid,
          username: username,
          email: email,
          role: 'user',
          favoriteCarIds: [],
        );
        await _firestore.collection('users').doc(user.uid).set(appUser.toMap());
        print('Registrierung und User-Doc erfolgreich für ${user.uid}');
        return appUser;
      }
      return null;
    } catch (e) {
      print('Registrierung-Fehler: $e');
      rethrow;
    }
  }

  // Login
  Future<AppUser?> login({required String email, required String password}) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(email: email, password: password);
      final user = credential.user;
      if (user != null) {
        final doc = await _firestore.collection('users').doc(user.uid).get();
        if (doc.exists) {
          print('User-Dokument gefunden für ${user.uid}');
          return AppUser.fromMap(doc.data()!, doc.id);
        } else {
          print('Kein User-Dokument für ${user.uid} gefunden!');
          return null; // <--- Hier trat wohl dein Problem auf!
        }
      }
      return null;
    } catch (e) {
      print('Login-Fehler: $e');
      rethrow; // Fehler bleibt im Provider sichtbar
    }
  }

  // Logout
  Future<void> logout() async {
    await _auth.signOut();
  }

  // Aktuell eingeloggter Nutzer (AppUser)
  Future<AppUser?> getCurrentUser() async {
    final user = _auth.currentUser;
    if (user != null) {
      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (doc.exists) {
        return AppUser.fromMap(doc.data()!, doc.id);
      }
    }
    return null;
  }

  // Rollenprüfung (true, falls User Admin ist)
  Future<bool> isAdmin() async {
    final appUser = await getCurrentUser();
    return appUser?.role == 'admin';
  }
}

