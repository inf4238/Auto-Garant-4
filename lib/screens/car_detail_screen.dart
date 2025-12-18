import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/car_model.dart' as car_model;
import '../models/comment_model.dart' as comment_model;
import '../provider/auth_provider.dart';
import '../services/db_service.dart';

class CarDetailScreen extends StatefulWidget {
  final String carId;
  const CarDetailScreen({super.key, required this.carId});

  @override
  State<CarDetailScreen> createState() => _CarDetailScreenState();
}

class _CarDetailScreenState extends State<CarDetailScreen> {
  final _commentController = TextEditingController();
  bool _isSending = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _sendComment(AuthProvider auth, DBService db) async {
    final text = _commentController.text.trim();
    final userId = auth.currentUser?.id ?? '';
    if (text.isEmpty || _isSending || userId.isEmpty) {
      print('[SEND] Senden abgebrochen (leer, busy, kein User): '
          'text="$text", busy=$_isSending, userId="$userId"');
      return;
    }
    setState(() => _isSending = true);
    final username = auth.currentUser?.username ?? 'Anonym';
    final comment = comment_model.Comment(
      id: '',
      userId: userId,
      username: username,
      text: text,
      createdAt: DateTime.now(),
    );
    try {
      print('[SEND] Sende Kommentar: User=$userId, Name=$username, Text="$text"');
      await db.addCommentToCar(widget.carId, comment);
      print('[SEND] Kommentar erfolgreich gespeichert!');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kommentar gespeichert.')),
      );
    } catch (e) {
      print('[SEND] FEHLER BEIM KOMMENTAR: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Fehler: Kommentar konnte nicht gespeichert werden: $e')),
      );
    }
    _commentController.clear();
    setState(() => _isSending = false);
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final db = DBService();

    return Scaffold(
      appBar: AppBar(title: const Text('Fahrzeugdetails')),
      body: StreamBuilder<car_model.Car?>(
        stream: db.carStreamById(widget.carId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final car = snapshot.data;
          if (car == null) {
            return const Center(child: Text('Auto nicht gefunden.'));
          }
          final userId = auth.currentUser?.id ?? '';
          final isFavorite = auth.currentUser?.favoriteCarIds.contains(car.id) ?? false;
          final hasLiked = car.likedByUserIds.contains(userId);

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Bilder-Slider mit Hero-Animation
                  SizedBox(
                    height: 200,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: car.imageUrls.length,
                      itemBuilder: (context, index) {
                        final url = car.imageUrls[index].trim();
                        return Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: url.startsWith('http')
                                ? Hero(
                              tag: 'car_image_${car.id}',
                              child: Image.network(
                                url,
                                width: 300,
                                height: 200,
                                fit: BoxFit.cover,
                              ),
                            )
                                : const Icon(Icons.directions_car, size: 60),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Titel
                  Text(
                    '${car.brand} ${car.model}',
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  Text('${car.year} • ${car.category}'),
                  const SizedBox(height: 16),

                  // Technische Details
                  const Text(
                    'Technische Daten',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  if (car.engineSize != null && car.engineSize!.isNotEmpty)
                    Text('Motorisierung: ${car.engineSize}'),
                  if (car.fuelType != null && car.fuelType!.isNotEmpty)
                    Text('Kraftstoff: ${car.fuelType}'),
                  if (car.transmission != null && car.transmission!.isNotEmpty)
                    Text('Getriebe: ${car.transmission}'),
                  if (car.driveType != null && car.driveType!.isNotEmpty)
                    Text('Antrieb: ${car.driveType}'),
                  if (car.emissionStandard != null && car.emissionStandard!.isNotEmpty)
                    Text('Abgasnorm: ${car.emissionStandard}'),
                  if (car.consumption != null && car.consumption!.isNotEmpty)
                    Text('Verbrauch: ${car.consumption}'),
                  const SizedBox(height: 16),

                  // Beschreibung
                  if (car.description != null && car.description!.isNotEmpty) ...[
                    const Text(
                      'Beschreibung',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(car.description!),
                    const SizedBox(height: 16),
                  ],

                  // Likes & Favoriten mit Animation beim Like
                  Row(
                    children: [
                      AnimatedScale(
                        scale: hasLiked ? 1.2 : 1.0,
                        duration: const Duration(milliseconds: 150),
                        curve: Curves.easeOut,
                        child: IconButton(
                          icon: Icon(
                            hasLiked ? Icons.thumb_up : Icons.thumb_up_outlined,
                            color: hasLiked ? Colors.blue : Colors.grey,
                          ),
                          tooltip: hasLiked ? 'Like entfernen' : 'Auto liken',
                          onPressed: () => auth.toggleLike(car),
                        ),
                      ),
                      Text('${car.likedByUserIds.length} Likes'),
                      const Spacer(),
                      IconButton(
                        icon: Icon(
                          isFavorite ? Icons.star : Icons.star_border,
                          color: isFavorite ? Colors.yellow : Colors.grey,
                        ),
                        tooltip:
                        isFavorite ? 'Favorit entfernen' : 'Zu Favoriten hinzufügen',
                        onPressed: () => auth.toggleFavorite(car.id),
                      ),
                    ],
                  ),

                  const Divider(height: 32),

                  // Kommentare
                  const Text('Kommentare', style: TextStyle(fontWeight: FontWeight.bold)),
                  StreamBuilder<List<comment_model.Comment>>(
                    stream: db.commentsStream(widget.carId),
                    builder: (context, commentSnap) {
                      if (commentSnap.connectionState == ConnectionState.waiting) {
                        return const Padding(
                          padding: EdgeInsets.all(24),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }
                      final comments = commentSnap.data ?? [];
                      if (comments.isEmpty) {
                        return const Padding(
                          padding: EdgeInsets.all(12),
                          child: Text('Noch keine Kommentare.'),
                        );
                      }
                      return Column(
                        children: comments
                            .map(
                              (comment) => ListTile(
                            leading: const CircleAvatar(child: Icon(Icons.person)),
                            title: Text(comment.username),
                            subtitle: Text(comment.text),
                            trailing: Text(
                              '${comment.createdAt.day}.${comment.createdAt.month}.${comment.createdAt.year}',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        )
                            .toList(),
                      );
                    },
                  ),
                  const SizedBox(height: 12),

                  // Kommentar-Eingabe
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _commentController,
                          enabled: !_isSending,
                          decoration: const InputDecoration(
                            hintText: 'Kommentar schreiben...',
                            border: OutlineInputBorder(),
                          ),
                          onSubmitted: (_) => _sendComment(auth, db),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.send),
                        tooltip: 'Absenden',
                        onPressed: () => _sendComment(auth, db),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}





