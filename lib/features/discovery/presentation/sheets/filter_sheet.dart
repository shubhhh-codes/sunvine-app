import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_tokens.dart';
import '../controllers/map_discovery_controller.dart';
import 'filter_chip_pill.dart';

class FilterSheet extends StatefulWidget {
  const FilterSheet({super.key});

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  bool _sunvineOnly = false;
  bool _availableOnly = false;
  String? _connector;
  int _minPowerKw = 0;
  bool _initialized = false;

  static const _connectors = ['CCS2', 'Type-2', 'CHAdeMO'];
  static const _powers = [
    (0, 'Any'),
    (22, '22 kW+'),
    (50, '50 kW+'),
    (120, '120 kW+'),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final d = MapDiscoveryScope.of(context);
    _sunvineOnly = d.onlySunvineOwned;
    _availableOnly = d.onlyAvailable;
    _connector = d.connectorFilter;
    _minPowerKw = d.minPowerKw;
  }

  void _reset() {
    setState(() {
      _sunvineOnly = false;
      _availableOnly = false;
      _connector = null;
      _minPowerKw = 0;
    });
  }

  int _previewCount(MapDiscoveryController d) {
    return d.allStations.where((s) {
      if (_sunvineOnly && !s.isSunvineOwned) return false;
      if (_availableOnly && !s.available) return false;
      if (_connector != null &&
          !s.connectors.any(
            (c) => c.toUpperCase().contains(_connector!.toUpperCase()),
          ) &&
          !s.chargers.any(
            (c) => c.connectorType.toUpperCase().contains(
              _connector!.toUpperCase(),
            ),
          )) {
        return false;
      }
      if (_minPowerKw > 0 && s.maxKw < _minPowerKw) return false;
      return true;
    }).length;
  }

  @override
  Widget build(BuildContext context) {
    final p = SunvinePalette.of(context);
    final discovery = MapDiscoveryScope.of(context);
    final matchCount = _previewCount(discovery);
    final ctaBg = p.isDark ? SunvineColors.primary : SunvineColors.navy;
    final ctaFg = p.isDark ? SunvineColors.navy : Colors.white;

    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(SunvineRadii.sheet),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: p.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text(
                    'Filter Chargers',
                    style: TextStyle(
                      color: p.textPrimary,
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: _reset,
                    child: Text(
                      'Reset',
                      style: TextStyle(
                        color: p.textSecondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _sectionTitle(p, 'Network'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  StitchFilterChip(
                    label: 'All EV',
                    active: !_sunvineOnly,
                    solidDark: true,
                    onTap: () => setState(() => _sunvineOnly = false),
                  ),
                  StitchFilterChip(
                    label: 'Sunvine Only',
                    active: _sunvineOnly,
                    solidDark: true,
                    onTap: () => setState(() => _sunvineOnly = true),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _sectionTitle(p, 'Connector Type'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final c in _connectors)
                    StitchFilterChip(
                      label: c == 'CCS2'
                          ? 'CCS2 (DC Fast)'
                          : c == 'Type-2'
                          ? 'Type-2 (AC)'
                          : c,
                      active: _connector == c,
                      onTap: () => setState(
                        () => _connector = _connector == c ? null : c,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              _sectionTitle(p, 'Minimum Power'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (kw, label) in _powers)
                    StitchFilterChip(
                      label: label,
                      active: _minPowerKw == kw,
                      onTap: () => setState(() => _minPowerKw = kw),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Show available chargers only',
                          style: TextStyle(
                            color: p.textPrimary,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Hide stations with all stalls occupied',
                          style: TextStyle(
                            color: p.textSecondary,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: _availableOnly,
                    activeTrackColor: SunvineColors.primary,
                    activeThumbColor: Colors.white,
                    onChanged: (v) => setState(() => _availableOnly = v),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    discovery.applyFilters(
                      onlySunvineOwned: _sunvineOnly,
                      onlyAvailable: _availableOnly,
                      connectorFilter: _connector,
                      clearConnector: _connector == null,
                      minPowerKw: _minPowerKw,
                    );
                    Navigator.of(context).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ctaBg,
                    foregroundColor: ctaFg,
                    elevation: 0,
                    shape: const StadiumBorder(),
                  ),
                  child: Text(
                    'Apply Filters ($matchCount stations)',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(SunvinePalette p, String label) => Text(
    label,
    style: TextStyle(
      color: p.textPrimary,
      fontSize: 13,
      fontWeight: FontWeight.w700,
    ),
  );
}
