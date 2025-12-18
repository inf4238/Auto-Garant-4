import 'package:flutter_test/flutter_test.dart';
import 'package:auto_app/models/car_model.dart';

void main() {
  group('Car model', () {
    test('toMap und fromMap sind konsistent', () {
      final original = Car(
        id: 'car123',
        brand: 'BMW',
        model: 'M3',
        year: 2020,
        category: 'Limousine',
        imageUrls: ['https://example.com/m3.jpg'],
        likedByUserIds: ['user1', 'user2'],
        comments: [],
        ownerId: 'owner123',
        description: 'Testauto',
        fuelType: 'Benzin',
        transmission: 'Automatik',
        engineSize: '3.0L',
        driveType: 'RWD',
        emissionStandard: 'Euro 6',
        consumption: '9l/100km',
      );

      final map = original.toMap();
      final recreated = Car.fromMap(map, original.id);

      expect(recreated.id, original.id);
      expect(recreated.brand, original.brand);
      expect(recreated.model, original.model);
      expect(recreated.year, original.year);
      expect(recreated.category, original.category);
      expect(recreated.imageUrls, original.imageUrls);
      expect(recreated.likedByUserIds, original.likedByUserIds);
      expect(recreated.ownerId, original.ownerId);
      expect(recreated.fuelType, original.fuelType);
      expect(recreated.transmission, original.transmission);
      expect(recreated.engineSize, original.engineSize);
      expect(recreated.driveType, original.driveType);
      expect(recreated.emissionStandard, original.emissionStandard);
      expect(recreated.consumption, original.consumption);
    });
  });
}

//Der Test prüft, ob Car-Modell korrekt in eine Map umgewandelt wird
//also ob toMap() und fromMap() konsistent sind