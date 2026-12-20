import 'package:flutter/material.dart';

import '../../app_colors.dart';
import '../../models.dart';
import '../../widgets.dart';

/// Lets the student choose budget, type and facilities.
/// The chosen filter is sent back to the Search screen.
class FiltersScreen extends StatefulWidget {
  final SearchFilter filter;

  const FiltersScreen({super.key, required this.filter});

  @override
  State<FiltersScreen> createState() => _FiltersScreenState();
}

class _FiltersScreenState extends State<FiltersScreen> {
  // Copies of the current filter, so closing the screen changes nothing.
  late RangeValues _budget = RangeValues(
    widget.filter.minRent.toDouble(),
    widget.filter.maxRent.toDouble(),
  );
  late final Set<String> _types = {...widget.filter.types};
  late final Set<String> _facilities = {...widget.filter.facilities};

  void _reset() {
    setState(() {
      _budget = RangeValues(
        SearchFilter.lowestRent.toDouble(),
        SearchFilter.highestRent.toDouble(),
      );
      _types.clear();
      _facilities.clear();
    });
  }

  void _apply() {
    Navigator.pop(
      context,
      SearchFilter(
        types: _types,
        facilities: _facilities,
        minRent: _budget.start.round(),
        maxRent: _budget.end.round(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                    tooltip: 'Close',
                  ),
                  const Text('Filters', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  TextButton(onPressed: _reset, child: const Text('Reset')),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const SectionTitle('Monthly budget'),
                  Text(
                    '${formatRent(_budget.start.round())} - ${formatRent(_budget.end.round())}',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary),
                  ),
                  RangeSlider(
                    values: _budget,
                    min: SearchFilter.lowestRent.toDouble(),
                    max: SearchFilter.highestRent.toDouble(),
                    divisions: 45,
                    onChanged: (values) => setState(() => _budget = values),
                  ),
                  const SizedBox(height: 16),
                  const SectionTitle('Accommodation type'),
                  LabelChips(
                    labels: propertyTypes,
                    selected: _types,
                    onTap: (label) => setState(() => toggleInSet(_types, label)),
                  ),
                  const SizedBox(height: 24),
                  const SectionTitle('Facilities'),
                  LabelChips(
                    labels: allFacilities,
                    selected: _facilities,
                    onTap: (label) => setState(() => toggleInSet(_facilities, label)),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: AppButton(text: 'Show results', onPressed: _apply),
            ),
          ],
        ),
      ),
    );
  }
}
