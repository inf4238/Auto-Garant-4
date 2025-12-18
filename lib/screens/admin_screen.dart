import 'package:flutter/material.dart';

// Adminbereich mit Links zu bestehenden Screens
class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Adminbereich'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              // Nur Navigation zurück zum Login (echter Logout passiert im Home)
              Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            const Text(
              'Verwaltungsbereich',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),

            // Fahrzeuge verwalten → zur Auto-Übersicht (HomeScreen)
            Card(
              child: ListTile(
                leading: const Icon(Icons.directions_car),
                title: const Text('Fahrzeuge verwalten'),
                subtitle:
                const Text('Hinzufügen, Bearbeiten, Löschen von Autos'),
                onTap: () {
                  Navigator.pushNamed(context, '/home');
                },
              ),
            ),

            // Kommentare & Beiträge moderieren → ForumScreen
            Card(
              child: ListTile(
                leading: const Icon(Icons.comment),
                title: const Text('Kommentare & Beiträge moderieren'),
                subtitle: const Text('Alle User-Kommentare im Überblick'),
                onTap: () {
                  Navigator.pushNamed(context, '/forum');
                },
              ),
            ),



            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'Hier kannst du als Admin Fahrzeuge, Beiträge und Nutzer über vorhandene Screens verwalten.\n'
                    'Die Detail-Aktionen (Löschen, Bearbeiten, Hinzufügen) machst du dann dort.',
                style: TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
