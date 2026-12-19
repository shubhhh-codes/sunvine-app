import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../data/prototype_stations.dart';
import '../controllers/map_discovery_controller.dart';
import 'map_home_overlays.dart';
import 'map_right_fabs.dart';
import 'station_card.dart';

class MapLayoutTabletop extends StatelessWidget {
  const MapLayoutTabletop({
    required this.mapWidget,
    required this.discovery,
    required this.filteredStations,
    required this.hingeBounds,
    required this.isNavigating,
    required this.onLocateTap,
    required this.onSelectStation,
    required this.onOpenStation,
    required this.onNavigateStation,
    required this.floatingSnackbar,
    super.key,
  });

  final Widget mapWidget;
  final MapDiscoveryController discovery;
  final List<PrototypeStation> filteredStations;
  final Rect hingeBounds;
  final bool isNavigating;
  final VoidCallback onLocateTap;
  final ValueChanged<PrototypeStation> onSelectStation;
  final ValueChanged<PrototypeStation> onOpenStation;
  final ValueChanged<PrototypeStation> onNavigateStation;
  final Widget? floatingSnackbar;

  @override
  Widget build(BuildContext context) {
    final topHeight = hingeBounds.top.clamp(160.0, 600.0);
    final hingeGap = hingeBounds.height.clamp(0.0, 64.0);

    return Column(
      children: [
        SizedBox(
          height: topHeight,
          width: double.infinity,
          child: Stack(
            children: [
              Positioned.fill(child: mapWidget),
              if (!isNavigating)
                Positioned(
                  right: 16,
                  bottom: 16,
                  child: MapRightFabs(
                    showListButton: false,
                    onLocateTap: onLocateTap,
                    onListTap: () {},
                  ),
                ),
              if (floatingSnackbar != null)
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 16,
                  child: Center(child: floatingSnackbar!),
                ),
            ],
          ),
        ),
        if (hingeGap > 0) SizedBox(height: hingeGap),
        Expanded(
          child: Material(
            color: SunvinePalette.of(context).surface,
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: MapTopOverlay(
                    showScrim: false,
                    selectedVehicle: discovery.selectedVehicle,
                    onlyAvailable: discovery.onlyAvailable,
                    onlyFast: discovery.onlyFast,
                    onlySunvineOwned: discovery.onlySunvineOwned,
                    availableCount: discovery.availableCount,
                    fastCount: discovery.fastCount,
                    sunvineCount: discovery.sunvineCount,
                    onVehicleChanged: discovery.setVehicle,
                    onToggleAvailable: discovery.toggleAvailable,
                    onToggleFast: discovery.toggleFast,
                    onToggleSunvineOwned: discovery.toggleSunvineOwned,
                  ),
                ),
                const SliverToBoxAdapter(
                  child: Divider(height: 1, color: SunvineColors.border),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                  sliver: SliverList.separated(
                    itemCount: filteredStations.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, i) {
                      final station = filteredStations[i];
                      final isSelected =
                          station.id == discovery.selectedStationId;
                      return Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 480),
                          child: isSelected
                              ? StationCardFull(
                                  station: station,
                                  selected: true,
                                  onTap: () => onSelectStation(station),
                                  onNavigate: () => onNavigateStation(station),
                                  onStart: () => onOpenStation(station),
                                )
                              : StationRowCompact(
                                  station: station,
                                  selected: false,
                                  showEta: true,
                                  onTap: () => onSelectStation(station),
                                ),
                        ),
                      );
                    },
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
