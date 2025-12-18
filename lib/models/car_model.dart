class Car {
  final String id;
  final String brand;
  final String model;
  final int year;
  final String category;
  final List<String> imageUrls;
  final List<String> likedByUserIds;
  final List<Comment> comments;
  final String? description;

  // Besitzer des Fahrzeugs (User, der es angelegt hat)
  final String ownerId;


  final String? fuelType;
  final String? transmission;
  final String? engineSize;
  final String? driveType;
  final String? emissionStandard;
  final String? consumption;

  Car({
    required this.id,
    required this.brand,
    required this.model,
    required this.year,
    required this.category,
    required this.imageUrls,
    required this.likedByUserIds,
    required this.comments,
    required this.ownerId,
    this.description,
    this.fuelType,
    this.transmission,
    this.engineSize,
    this.driveType,
    this.emissionStandard,
    this.consumption,
  });

  factory Car.fromMap(Map<String, dynamic> data, String documentId) {
    return Car(
      id: documentId,
      brand: data['brand'] ?? '',
      model: data['model'] ?? '',
      year: data['year'] ?? 0,
      category: data['category'] ?? '',
      imageUrls: List<String>.from(data['imageUrls'] ?? []),
      likedByUserIds: List<String>.from(data['likedByUserIds'] ?? []),
      comments: (data['comments'] as List<dynamic>? ?? [])
          .map((c) => Comment.fromMap(Map<String, dynamic>.from(c)))
          .toList(),
      description: data['description'],
      ownerId: data['ownerId'] ?? '',

      fuelType: data['fuelType'] ?? data['fueltype'], // beide Schreibweisen abfangen
      transmission: data['transmission'],
      engineSize: data['engineSize'] ?? data['engine-size'], // falls im Firestore engine-size steht
      driveType: data['driveType'],
      emissionStandard: data['emissionStandard'],
      consumption: data['consumption'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'brand': brand,
      'model': model,
      'year': year,
      'category': category,
      'imageUrls': imageUrls,
      'likedByUserIds': likedByUserIds,
      'comments': comments.map((c) => c.toMap()).toList(),
      'description': description,
      'ownerId': ownerId,

      'fuelType': fuelType,
      'transmission': transmission,
      'engineSize': engineSize,
      'driveType': driveType,
      'emissionStandard': emissionStandard,
      'consumption': consumption,
    };
  }
}

class Comment {
  final String userId;
  final String username;
  final String text;
  final DateTime createdAt;

  Comment({
    required this.userId,
    required this.username,
    required this.text,
    required this.createdAt,
  });

  factory Comment.fromMap(Map<String, dynamic> data) {
    return Comment(
      userId: data['userId'] ?? '',
      username: data['username'] ?? '',
      text: data['text'] ?? '',
      createdAt: DateTime.tryParse(data['createdAt'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'username': username,
      'text': text,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}


