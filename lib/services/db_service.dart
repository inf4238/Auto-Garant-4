import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/car_model.dart' as car_model;
import '../models/comment_model.dart' as comment_model;
import '../models/user_model.dart';

class DBService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Alle Autos abrufen
  Future<List<car_model.Car>> getCars() async {
    final query = await _firestore.collection('cars').get();
    return query.docs
        .map((doc) => car_model.Car.fromMap(doc.data(), doc.id))
        .toList();
  }

  // Stream aller Autos (für HomeScreen)
  Stream<List<car_model.Car>> carStream() {
    return _firestore.collection('cars').snapshots().map(
          (query) => query.docs
          .map(
            (doc) => car_model.Car.fromMap(doc.data(), doc.id),
      )
          .toList(),
    );
  }

  // Einzelnes Auto abrufen
  Future<car_model.Car?> getCarById(String id) async {
    final doc = await _firestore.collection('cars').doc(id).get();
    if (doc.exists) {
      return car_model.Car.fromMap(doc.data()!, doc.id);
    }
    return null;
  }

  // Einzelnes Auto live als Stream (für Details)
  Stream<car_model.Car?> carStreamById(String carId) {
    return _firestore.collection('cars').doc(carId).snapshots().map(
          (doc) => doc.exists
          ? car_model.Car.fromMap(doc.data()!, doc.id)
          : null,
    );
  }

  // Neues Auto anlegen
  Future<void> addCar(car_model.Car car) async {
    await _firestore.collection('cars').add(car.toMap());
  }

  // Auto aktualisieren
  Future<void> updateCar(car_model.Car car) async {
    await _firestore.collection('cars').doc(car.id).update(car.toMap());
  }

  // Auto löschen
  Future<void> deleteCar(String id) async {
    await _firestore.collection('cars').doc(id).delete();
  }

  // Kommentar in Subcollection speichern (FORUM, NEU)
  Future<void> addCommentToCar(
      String carId,
      comment_model.Comment comment,
      ) async {
    await _firestore
        .collection('cars')
        .doc(carId)
        .collection('comments')
        .add(comment.toMap());
  }

  // Alle Kommentare zu einem Auto streamen (FORUM, NEU)
  Stream<List<comment_model.Comment>> commentsStream(String carId) {
    return _firestore
        .collection('cars')
        .doc(carId)
        .collection('comments')
        .orderBy('createdAt')
        .snapshots()
        .map(
          (query) => query.docs
          .map(
            (doc) =>
            comment_model.Comment.fromMap(doc.data(), doc.id),
      )
          .toList(),
    );
  }

  // Favoriten-Logik für User
  Future<void> addCarToFavorites(String userId, String carId) async {
    final userDoc = _firestore.collection('users').doc(userId);
    await userDoc.update({
      'favoriteCarIds': FieldValue.arrayUnion([carId]),
    });
  }

  Future<void> removeCarFromFavorites(String userId, String carId) async {
    final userDoc = _firestore.collection('users').doc(userId);
    await userDoc.update({
      'favoriteCarIds': FieldValue.arrayRemove([carId]),
    });
  }

  // Autos liken/entliken
  Future<void> toggleLikeOnCar(String carId, String userId) async {
    final carDoc = _firestore.collection('cars').doc(carId);
    final doc = await carDoc.get();
    final data = doc.data();
    final likedByUserIds =
    List<String>.from(data?['likedByUserIds'] ?? []);

    if (likedByUserIds.contains(userId)) {
      await carDoc.update({
        'likedByUserIds': FieldValue.arrayRemove([userId]),
      });
    } else {
      await carDoc.update({
        'likedByUserIds': FieldValue.arrayUnion([userId]),
      });
    }
  }
}

