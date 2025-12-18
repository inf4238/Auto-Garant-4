class AppUser {
  final String id;
  final String username;
  final String email;
  final String role; // 'user' oder 'admin'
  final List<String> favoriteCarIds;

  AppUser({
    required this.id,
    required this.username,
    required this.email,
    required this.role,
    required this.favoriteCarIds,
  });

  factory AppUser.fromMap(Map<String, dynamic> data, String documentId) {
    return AppUser(
      id: documentId,
      username: data['username'] ?? '',
      email: data['email'] ?? '',
      role: data['role'] ?? 'user',
      favoriteCarIds: List<String>.from(data['favoriteCarIds'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'username': username,
      'email': email,
      'role': role,
      'favoriteCarIds': favoriteCarIds,
    };
  }
}
