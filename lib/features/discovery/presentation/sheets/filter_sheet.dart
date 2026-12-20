import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../shared/widgets/sunvine_widgets.dart';

class FilterSheet extends StatefulWidget {
  const FilterSheet({super.key});

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  int _selectedCategory = 0;
  final Set<String> _selectedOptions = {'2-Wheeler', 'CCS-2', 'Available'};

  static const _categories = [
    'My Vehicles',
    'Connectors',
    'kW Rating',
    'AC/DC',
    'Opening Hours',
    'Networks',
    'Offers',
    'AutoCharge',
    'Amenities',
    'Ratings',
  ];

  static const Map<int, List<String>> _options = {
    0: ['2-Wheeler', '4-Wheeler'],
    1: ['CCS-2', 'Type-2', 'CHAdeMO', 'GB/T'],
    2: ['Up to 7kW', '15kW - 30kW', '60kW+'],
    3: ['AC', 'DC'],
    4: ['Open 24/7', 'Open Now'],
    5: ['Sunvine Network', 'Public Partners'],
    6: ['MILES Cashback', 'Discounted'],
    7: ['AutoCharge Enabled'],
    8: ['Restroom', 'Cafe', 'Wi-Fi', 'Parking'],
    9: ['4.5+ Stars', '4.0+ Stars'],
  };

  @override
  Widget build(BuildContext context) {
    final activeItems = _options[_selectedCategory] ?? const [];
    return Container(
      height: MediaQuery.of(context).size.height * 0.84,
      decoration: const BoxDecoration(
        color: SunvineColors.canvas,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(SunvineRadii.sheet),
        ),
      ),
      child: Column(
        children: [
          const SizedBox(height: 10),
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: SunvineColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
                Expanded(
                  child: Text(
                    'Filters',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: SunvinePalette.of(context).textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => setState(_selectedOptions.clear),
                  child: const Text(
                    'Clear all',
                    style: TextStyle(
                      color: SunvineColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 136,
                  child: Container(
                    color: SunvinePalette.of(context).surfaceMuted,
                    child: ListView.builder(
                      itemCount: _categories.length,
                      itemBuilder: (context, i) {
                        final active = i == _selectedCategory;
                        final p = SunvinePalette.of(context);
                        return InkWell(
                          onTap: () => setState(() => _selectedCategory = i),
                          child: Container(
                            color: active ? p.surface : p.surfaceMuted,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 16,
                            ),
                            child: Text(
                              _categories[i],
                              style: TextStyle(
                                color: p.textPrimary,
                                fontSize: 13,
                                fontWeight: active
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: activeItems.map((opt) {
                          final selected = _selectedOptions.contains(opt);
                          return FilterChipPill(
                            label: opt,
                            selected: selected,
                            onTap: () => setState(() {
                              if (selected) {
                                _selectedOptions.remove(opt);
                              } else {
                                _selectedOptions.add(opt);
                              }
                            }),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
              child: PrimaryButton(
                label: 'Show 2506 Charging Points',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
