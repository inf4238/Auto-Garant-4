import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/car_model.dart';
import '../provider/auth_provider.dart';
import '../services/db_service.dart';

class CreateCarScreen extends StatefulWidget {
  const CreateCarScreen({super.key});

  @override
  State<CreateCarScreen> createState() => _CreateCarScreenState();
}

class _CreateCarScreenState extends State<CreateCarScreen> {
  final _formKey = GlobalKey<FormState>();
  final _brandCtrl = TextEditingController();
  final _modelCtrl = TextEditingController();
  final _yearCtrl = TextEditingController();
  final _categoryCtrl = TextEditingController();
  final _imageUrlCtrl = TextEditingController();
  final _fuelTypeCtrl = TextEditingController();
  final _transmissionCtrl = TextEditingController();
  final _engineSizeCtrl = TextEditingController();
  final _driveTypeCtrl = TextEditingController();
  final _emissionCtrl = TextEditingController();
  final _consumptionCtrl = TextEditingController();

  bool _isSaving = false;

  @override
  void dispose() {
    _brandCtrl.dispose();
    _modelCtrl.dispose();
    _yearCtrl.dispose();
    _categoryCtrl.dispose();
    _imageUrlCtrl.dispose();
    _fuelTypeCtrl.dispose();
    _transmissionCtrl.dispose();
    _engineSizeCtrl.dispose();
    _driveTypeCtrl.dispose();
    _emissionCtrl.dispose();
    _consumptionCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveCar() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = Provider.of<AuthProvider>(context, listen: false);
    final user = auth.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bitte zuerst einloggen.')),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final year = int.tryParse(_yearCtrl.text.trim()) ?? 0;
      final imageUrl = _imageUrlCtrl.text.trim();

      final car = Car(
        id: '', // Firestore generiert ID
        brand: _brandCtrl.text.trim(),
        model: _modelCtrl.text.trim(),
        year: year,
        category: _categoryCtrl.text.trim(),
        imageUrls: imageUrl.isEmpty ? [] : [imageUrl],
        likedByUserIds: [],
        comments: [],
        ownerId: user.id,
        description: null,
        fuelType: _fuelTypeCtrl.text.trim().isEmpty ? null : _fuelTypeCtrl.text.trim(),
        transmission: _transmissionCtrl.text.trim().isEmpty ? null : _transmissionCtrl.text.trim(),
        engineSize: _engineSizeCtrl.text.trim().isEmpty ? null : _engineSizeCtrl.text.trim(),
        driveType: _driveTypeCtrl.text.trim().isEmpty ? null : _driveTypeCtrl.text.trim(),
        emissionStandard: _emissionCtrl.text.trim().isEmpty ? null : _emissionCtrl.text.trim(),
        consumption: _consumptionCtrl.text.trim().isEmpty ? null : _consumptionCtrl.text.trim(),
      );

      await DBService().addCar(car);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Auto erfolgreich erstellt.')),
      );
      Navigator.pop(context); // zurück zur Übersicht
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Fehler beim Erstellen: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Neues Auto erstellen'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _brandCtrl,
                decoration: const InputDecoration(
                  labelText: 'Marke',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                v == null || v.trim().isEmpty ? 'Bitte Marke angeben' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _modelCtrl,
                decoration: const InputDecoration(
                  labelText: 'Modell',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                v == null || v.trim().isEmpty ? 'Bitte Modell angeben' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _yearCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Baujahr',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                v == null || v.trim().isEmpty ? 'Bitte Baujahr angeben' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _categoryCtrl,
                decoration: const InputDecoration(
                  labelText: 'Kategorie (z.B. Limousine, SUV)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _imageUrlCtrl,
                decoration: const InputDecoration(
                  labelText: 'Bild-URL (optional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _fuelTypeCtrl,
                decoration: const InputDecoration(
                  labelText: 'Kraftstoff (optional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _transmissionCtrl,
                decoration: const InputDecoration(
                  labelText: 'Getriebe (optional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _engineSizeCtrl,
                decoration: const InputDecoration(
                  labelText: 'Motorgröße (optional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _driveTypeCtrl,
                decoration: const InputDecoration(
                  labelText: 'Antriebsart (optional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _emissionCtrl,
                decoration: const InputDecoration(
                  labelText: 'Abgasnorm (optional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _consumptionCtrl,
                decoration: const InputDecoration(
                  labelText: 'Verbrauch (optional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveCar,
                  child: _isSaving
                      ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                      : const Text('Speichern'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
