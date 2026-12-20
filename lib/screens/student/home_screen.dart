import 'package:flutter/material.dart';

import '../../dummy_data.dart';
import '../../models.dart';
import '../../widgets.dart';
import 'filters_screen.dart';
import 'property_card.dart';

/// Search tab: find places by area, type, rent and facilities.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  SearchFilter _filter = SearchFilter();
  String _search = '';

  /// Only approved places that match the search text and the filters.
  List<Property> get _results {
    return properties.where((property) {
      if (property.status != 'Approved') return false;
      if (!property.area.toLowerCase().contains(_search.toLowerCase())) return false;
      if (_filter.types.isNotEmpty && !_filter.types.contains(property.type)) return false;
      if (!_filter.facilities.every((f) => property.facilities.contains(f))) return false;
      return property.rent >= _filter.minRent && property.rent <= _filter.maxRent;
    }).toList();
  }

  Future<void> _openFilters() async {
    final newFilter = await Navigator.push<SearchFilter>(
      context,
      MaterialPageRoute(builder: (context) => FiltersScreen(filter: _filter)),
    );
    if (newFilter != null && mounted) {
      setState(() => _filter = newFilter);
    }
  }

  @override
  Widget build(BuildContext context) {
    final results = _results;

    return SafeArea(
      child: Column(
        children: [
          const ScreenHeader(
            title: 'Find your place',
            subtitle: 'Rooms, hostels and flats near your campus',
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: (value) => setState(() => _search = value),
                    decoration: const InputDecoration(
                      hintText: 'Search by city or area',
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton.filled(
                  onPressed: _openFilters,
                  icon: const Icon(Icons.tune),
                  tooltip: 'Filters',
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: LabelChips(
              labels: const ['All', 'Hostel', 'Room', 'Flat', 'Shared'],
              selected: _filter.types.isEmpty ? {'All'} : _filter.types,
              onTap: (label) => setState(() {
                _filter.types = label == 'All' ? <String>{} : {label};
              }),
            ),
          ),
          Expanded(
            child: results.isEmpty
                ? const Center(child: Text('No places match your search.'))
                : ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      for (final property in results)
                        PropertyCard(property: property, onChanged: () => setState(() {})),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
