import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../shared/widgets/sunvine_widgets.dart';
import '../../data/prototype_stations.dart';
import '../controllers/map_discovery_controller.dart';
import '../sheets/filter_sheet.dart';
import 'nearby_station_row.dart';
import 'station_skeleton_list.dart';

class NearbyStationsListView extends StatelessWidget {
  const NearbyStationsListView({
    required this.stations,
    required this.onBack,
    required this.onOpenStation,
    required this.onNavigateStation,
    this.mapWidget,
    super.key,
  });

  final List<PrototypeStation> stations;
  final VoidCallback onBack;
  final ValueChanged<PrototypeStation> onOpenStation;
  final ValueChanged<PrototypeStation> onNavigateStation;
  final Widget? mapWidget;

  @override
  Widget build(BuildContext context) {
    final p = SunvinePalette.of(context);
    final discovery = MapDiscoveryScope.of(context);
    final topPad = MediaQuery.paddingOf(context).top;

    return Column(
      children: [
        if (mapWidget != null)
          Expanded(
            flex: 4,
            child: Stack(
              children: [
                mapWidget!,
                Positioned(
                  top: topPad + 10,
                  left: 14,
                  child: Material(
                    color: p.surface,
                    shape: CircleBorder(side: BorderSide(color: p.border)),
                    elevation: 3,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: onBack,
                      child: SizedBox(
                        width: 40,
                        height: 40,
                        child: Icon(
                          Icons.arrow_back_rounded,
                          color: p.textPrimary,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 4),
              child: Row(
                children: [
                  IconButton(
                    onPressed: onBack,
                    icon: Icon(Icons.arrow_back_rounded, color: p.textPrimary),
                  ),
                  Text(
                    'Nearby Stations (${stations.length})',
                    style: TextStyle(
                      color: p.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        Expanded(
          flex: 6,
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: p.isDark ? SunvineColors.navy : p.surfaceMuted,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(SunvineRadii.sheet),
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x14000712),
                  blurRadius: 12,
                  offset: Offset(0, -3),
                ),
              ],
            ),
            child: Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: p.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      _SplitChip(
                        label: 'Available',
                        active: discovery.onlyAvailable,
                        onTap: discovery.toggleAvailable,
                      ),
                      const SizedBox(width: 8),
                      _SplitChip(
                        label: 'Filters',
                        icon: Icons.tune_rounded,
                        active: false,
                        onTap: () => showSunvineSheet<void>(
                          context: context,
                          transparent: true,
                          builder: (_) => const FilterSheet(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _SplitChip(
                        label: 'Fast DC',
                        active: discovery.onlyFast,
                        onTap: discovery.toggleFast,
                      ),
                      for (final km in [4.0, 8.0, 16.0]) ...[
                        const SizedBox(width: 8),
                        _SplitChip(
                          label: '${km.toInt()} km',
                          active: discovery.maxDistanceKm == km,
                          onTap: () => discovery.setMaxDistanceKm(km),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: discovery.loadingStations && stations.isEmpty
                      ? const StationSkeletonList()
                      : stations.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              discovery.stationsError ??
                                  'No charging stations match your filters.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: p.textSecondary),
                            ),
                          ),
                        )
                      : ListView.separated(
                          padding: EdgeInsets.fromLTRB(
                            14,
                            4,
                            14,
                            MediaQuery.paddingOf(context).bottom + 18,
                          ),
                          itemCount: stations.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, i) => NearbyStationRow(
                            station: stations[i],
                            onTap: () => onOpenStation(stations[i]),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SplitChip extends StatelessWidget {
  const _SplitChip({
    required this.label,
    required this.active,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final p = SunvinePalette.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
        decoration: BoxDecoration(
          color: active ? p.chipSelectedBg : p.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: active ? p.chipSelectedBg : p.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 14,
                color: active ? p.chipSelectedFg : p.textPrimary,
              ),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: TextStyle(
                color: active ? p.chipSelectedFg : p.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
