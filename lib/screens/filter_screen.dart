import 'package:flutter/material.dart';

class CarFilter {
  final String? brand;
  final String? category;
  final String? model;
  final int? year;

  CarFilter({this.brand, this.category, this.model, this.year});
}

class FilterScreen extends StatefulWidget {
  final CarFilter initialFilter;
  final List<String> brands;
  final List<String> categories;
  final List<String> models;
  final List<int> years;

  const FilterScreen({
    super.key,
    required this.initialFilter,
    required this.brands,
    required this.categories,
    required this.models,
    required this.years,
  });

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  String? selectedBrand;
  String? selectedCategory;
  String? selectedModel;
  int? selectedYear;

  @override
  void initState() {
    super.initState();
    selectedBrand = widget.initialFilter.brand;
    selectedCategory = widget.initialFilter.category;
    selectedModel = widget.initialFilter.model;
    selectedYear = widget.initialFilter.year;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Filter einstellen'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<String>(
              value: selectedBrand,
              items: widget.brands.map((b) =>
                  DropdownMenuItem(value: b, child: Text(b))).toList(),
              onChanged: (value) => setState(() => selectedBrand = value),
              decoration: const InputDecoration(labelText: 'Automarke'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: selectedCategory,
              items: widget.categories.map((c) =>
                  DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (value) => setState(() => selectedCategory = value),
              decoration: const InputDecoration(labelText: 'Kategorie'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: selectedModel,
              items: widget.models.map((m) =>
                  DropdownMenuItem(value: m, child: Text(m))).toList(),
              onChanged: (value) => setState(() => selectedModel = value),
              decoration: const InputDecoration(labelText: 'Modell'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              value: selectedYear,
              items: widget.years.map((y) =>
                  DropdownMenuItem(value: y, child: Text('$y'))).toList(),
              onChanged: (value) => setState(() => selectedYear = value),
              decoration: const InputDecoration(labelText: 'Baujahr'),
            ),
            const Spacer(),
            ElevatedButton.icon(
              icon: const Icon(Icons.check),
              label: const Text('Filter übernehmen'),
              onPressed: () {
                Navigator.pop(
                  context,
                  CarFilter(
                    brand: selectedBrand,
                    category: selectedCategory,
                    model: selectedModel,
                    year: selectedYear,
                  ),
                );
              },
            ),
            TextButton(
              child: const Text('Zurücksetzen'),
              onPressed: () {
                setState(() {
                  selectedBrand = null;
                  selectedCategory = null;
                  selectedModel = null;
                  selectedYear = null;
                });
              },
            ),
          ],
        ),
      ),
    );
  }
}
