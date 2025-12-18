import 'package:flutter/material.dart';
import '../models/car_model.dart';

class CarCard extends StatelessWidget {
  final Car car;
  final VoidCallback? onTap;
  final bool isFavorite;
  final VoidCallback? onFavoriteToggle;

  // NEU: optionaler Callback für Admin-Löschen
  final VoidCallback? onAdminDelete;

  const CarCard({
    super.key,
    required this.car,
    this.onTap,
    this.isFavorite = false,
    this.onFavoriteToggle,
    this.onAdminDelete, // NEU
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: 3,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        splashColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
        highlightColor: Colors.transparent,
        child: Row(
          children: [
            // Bild mit Hero-Animation
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(14),
                bottomLeft: Radius.circular(14),
              ),
              child: car.imageUrls.isNotEmpty
                  ? Hero(
                tag: 'car_image_${car.id}',
                child: Image.network(
                  car.imageUrls.first,
                  width: 110,
                  height: 80,
                  fit: BoxFit.cover,
                ),
              )
                  : Container(
                width: 110,
                height: 80,
                color: Colors.grey[300],
                child: const Icon(
                  Icons.directions_car,
                  size: 40,
                  color: Colors.grey,
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${car.brand} ${car.model}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${car.year} • ${car.category}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                    if (car.fuelType != null && car.fuelType!.isNotEmpty)
                      Text(
                        car.fuelType!,
                        style: const TextStyle(
                            fontSize: 12, color: Colors.grey),
                      ),
                  ],
                ),
              ),
            ),
            // Favoriten-Stern
            IconButton(
              icon: Icon(
                isFavorite ? Icons.star : Icons.star_border,
                color: isFavorite ? Colors.amber : Colors.grey,
              ),
              onPressed: onFavoriteToggle,
              tooltip: isFavorite
                  ? 'Aus Favoriten entfernen'
                  : 'Zu Favoriten hinzufügen',
            ),
            // NEU: Löschen-Icon nur anzeigen, wenn Callback gesetzt ist (Admin)
            if (onAdminDelete != null)
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                tooltip: 'Auto löschen (Admin)',
                onPressed: onAdminDelete,
              ),
          ],
        ),
      ),
    );
  }
}

