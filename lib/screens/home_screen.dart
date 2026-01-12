import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/car_model.dart';
import '../widgets/car_card.dart';
import '../services/db_service.dart';
import '../provider/auth_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedBrand = 'Alle';
  String _selectedFuel = 'Alle';
  bool _showFavoritesOnly = false;

  @override
  Widget build(BuildContext context) {
    final db = DBService();
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Auto-Übersicht'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            tooltip: 'Neues Auto erstellen',
            onPressed: () {
              Navigator.pushNamed(context, '/createCar');
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Abmelden',
            onPressed: () async {
              await auth.logout();
              Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
      ),
      drawer: _buildDrawer(context, auth),
      body: StreamBuilder<List<Car>>(
        stream: db.carStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text('Fehler beim Laden der Daten.'));
          }
          final cars = snapshot.data ?? [];
          if (cars.isEmpty) {
            return const Center(child: Text('Keine Autos gefunden.'));
          }

          final currentUser = auth.currentUser;
          final favoriteIds = currentUser?.favoriteCarIds ?? [];

          // Verfügbare Marken und Kraftstoffe für Dropdowns
          final brands = <String>{
            'Alle',
            ...cars.map((c) => c.brand).where((b) => b.isNotEmpty),
          }.toList()
            ..sort();
          final fuels = <String>{
            'Alle',
            ...cars.map((c) => c.fuelType ?? '').where((f) => f.isNotEmpty),
          }.toList()
            ..sort();

          // Gefilterte Liste
          final filteredCars = cars.where((car) {
            final brandOk =
                _selectedBrand == 'Alle' || car.brand == _selectedBrand;
            final fuelOk =
                _selectedFuel == 'Alle' || (car.fuelType ?? '') == _selectedFuel;
            final favoriteOk =
                !_showFavoritesOnly || favoriteIds.contains(car.id);
            return brandOk && fuelOk && favoriteOk;
          }).toList();

          if (filteredCars.isEmpty) {
            return Column(
              children: [
                _buildFilterRow(brands, fuels),
                const Expanded(
                  child: Center(
                    child: Text('Keine Autos für diese Filter gefunden.'),
                  ),
                ),
              ],
            );
          }

          return Column(
            children: [
              _buildFilterRow(brands, fuels),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ), // Padding um die Auto-Karten
                  itemCount: filteredCars.length,
                  itemBuilder: (context, index) {
                    final car = filteredCars[index];
                    final isFav =
                        auth.currentUser?.favoriteCarIds.contains(car.id) ??
                            false;
                    return CarCard(
                      car: car,
                      isFavorite: isFav,
                      onFavoriteToggle: () => auth.toggleFavorite(car.id),
                      onTap: () => Navigator.pushNamed(
                        context,
                        '/carDetail',
                        arguments: car.id,
                      ),
                      // NEU: Lösch-Button nur für Admins
                      onAdminDelete: auth.isAdmin
                          ? () async {
                        final confirmed = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Auto löschen'),
                            content: Text(
                              'Möchtest du "${car.brand} ${car.model}" wirklich löschen?',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () =>
                                    Navigator.pop(ctx, false),
                                child: const Text('Abbrechen'),
                              ),
                              ElevatedButton(
                                onPressed: () =>
                                    Navigator.pop(ctx, true),
                                child: const Text('Löschen'),
                              ),
                            ],
                          ),
                        );
                        if (confirmed == true) {
                          await db.deleteCar(car.id);
                        }
                      }
                          : null,
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.forum),
        tooltip: 'Forum/Blog öffnen',
        onPressed: () => Navigator.pushNamed(context, '/forum'),
      ),
    );
  }

  Widget _buildFilterRow(List<String> brands, List<String> fuels) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          // Marken-Filter
          Expanded(
            child: DropdownButtonFormField<String>(
              value: _selectedBrand,
              decoration: const InputDecoration(
                labelText: 'Marke',
                border: OutlineInputBorder(),
              ),
              items: brands
                  .map(
                    (b) => DropdownMenuItem(
                  value: b,
                  child: Text(b),
                ),
              )
                  .toList(),
              onChanged: (value) {
                if (value == null) return;
                setState(() => _selectedBrand = value);
              },
            ),
          ),
          const SizedBox(width: 12),
          // Kraftstoff-Filter
          Expanded(
            child: DropdownButtonFormField<String>(
              value: _selectedFuel,
              decoration: const InputDecoration(
                labelText: 'Kraftstoff',
                border: OutlineInputBorder(),
              ),
              items: fuels
                  .map(
                    (f) => DropdownMenuItem(
                  value: f,
                  child: Text(f),
                ),
              )
                  .toList(),
              onChanged: (value) {
                if (value == null) return;
                setState(() => _selectedFuel = value);
              },
            ),
          ),
        ],
      ),
    );
  }

  Drawer _buildDrawer(BuildContext context, AuthProvider auth) {
    final user = auth.currentUser;
    final username = user?.username ?? 'Gast';
    final email = user?.email ?? '';

    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            accountName: Text(username),
            accountEmail: Text(email),
            currentAccountPicture: const CircleAvatar(
              child: Icon(Icons.person),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.directions_car),
            title: const Text('Autoübersicht'),
            onTap: () {
              setState(() {
                _showFavoritesOnly = false;
                _selectedBrand = 'Alle';
                _selectedFuel = 'Alle';
              });
              Navigator.pop(context); // Drawer schließen
            },
          ),
          ListTile(
            leading: const Icon(Icons.star),
            title: const Text('Meine Favoriten'),
            onTap: () {
              setState(() {
                _showFavoritesOnly = true;
              });
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.add_circle_outline),
            title: const Text('Neues Auto erstellen'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/createCar');
            },
          ),
          ListTile(
            leading: const Icon(Icons.forum),
            title: const Text('Forum'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/forum');
            },
          ),
          const Spacer(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Abmelden'),
            onTap: () async {
              Navigator.pop(context);
              await auth.logout();
              if (context.mounted) {
                Navigator.pushReplacementNamed(context, '/login');
              }
            },
          ),
        ],
      ),
    );
  }
}
