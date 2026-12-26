import 'package:flutter/material.dart';

import '../../models.dart';
import '../../services/firebase_service.dart';
import '../../widgets.dart';
import 'filters_screen.dart';
import 'property_card.dart';

/// Search tab: find places live from Cloud Firestore by area, type, rent and facilities.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  SearchFilter _filter = SearchFilter();
  String _search = '';

  Future<void> _openFilters() async {
    final newFilter = await Navigator.push<SearchFilter>(
      context,
      MaterialPageRoute(builder: (context) => FiltersScreen(filter: _filter)),
    );
    if (newFilter != null && mounted) {
      setState(() => _filter = newFilter);
    }
  }

  List<Property> _filterProperties(List<Property> all) {
    return all.where((property) {
      if (property.status != 'Approved') return false;
      if (!property.area.toLowerCase().contains(_search.toLowerCase()) &&
          !property.name.toLowerCase().contains(_search.toLowerCase())) {
        return false;
      }
      if (_filter.types.isNotEmpty && !_filter.types.contains(property.type)) return false;
      if (!_filter.facilities.every((f) => property.facilities.contains(f))) return false;
      return property.rent >= _filter.minRent && property.rent <= _filter.maxRent;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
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
            child: StreamBuilder<List<Property>>(
              stream: FirebaseService.getPropertiesStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final rawList = snapshot.data ?? [];
                final results = _filterProperties(rawList);

                if (results.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'No approved listings in Cloud Firestore database.\nOwners can add new listings in the Owner Portal!',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey, height: 1.4),
                      ),
                    ),
                  );
                }

                return ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    for (final property in results)
                      PropertyCard(property: property, onChanged: () => setState(() {})),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
