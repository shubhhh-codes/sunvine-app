import 'package:material_ui/material_ui.dart';

import '../../data/prototype_stations.dart';
import '../controllers/map_discovery_controller.dart';
import 'map_home_overlays.dart';
import 'map_right_fabs.dart';
import 'nearby_stations_list.dart';
import 'station_carousel_sheet.dart';

class MapLayoutCompact extends StatelessWidget {
  const MapLayoutCompact({
    required this.mapWidget,
    required this.discovery,
    required this.filteredStations,
    required this.isNavigating,
    required this.sheetHeightNotifier,
    required this.peekHeightNotifier,
    required this.onLocateTap,
    required this.onPageChanged,
    required this.onSelectStation,
    required this.onOpenStation,
    required this.onNavigateStation,
    required this.floatingSnackbar,
    this.onSheetExpandChanged,
    super.key,
  });

  final Widget mapWidget;
  final MapDiscoveryController discovery;
  final List<PrototypeStation> filteredStations;
  final bool isNavigating;
  final ValueNotifier<double> sheetHeightNotifier;
  final ValueNotifier<double> peekHeightNotifier;
  final VoidCallback onLocateTap;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<PrototypeStation> onSelectStation;
  final ValueChanged<PrototypeStation> onOpenStation;
  final ValueChanged<PrototypeStation> onNavigateStation;
  final Widget? floatingSnackbar;
  final ValueChanged<bool>? onSheetExpandChanged;

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);

    return Stack(
      children: [
        if (discovery.isListView)
          NearbyStationsListView(
            stations: filteredStations,
            onBack: () => discovery.setListView(false),
            onOpenStation: onOpenStation,
            onNavigateStation: onNavigateStation,
          )
        else
          mapWidget,
        if (!discovery.isListView && !isNavigating)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: MapTopOverlay(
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
        if (!discovery.isListView && !isNavigating)
          ValueListenableBuilder<double>(
            valueListenable: peekHeightNotifier,
            builder: (context, peekHeight, child) => Positioned(
              right: pad.right + 16,
              bottom: peekHeight + 12,
              child: child!,
            ),
            child: MapRightFabs(
              onLocateTap: onLocateTap,
              onListTap: () => discovery.setListView(true),
            ),
          ),
        if (!discovery.isListView &&
            !isNavigating &&
            filteredStations.isNotEmpty)
          StationCarouselSheet(
            stations: filteredStations,
            selectedStationId: discovery.selectedStationId,
            sheetHeightNotifier: sheetHeightNotifier,
            peekHeightNotifier: peekHeightNotifier,
            onPageChanged: onPageChanged,
            onSelectStation: onSelectStation,
            onOpenStation: onOpenStation,
            onNavigateStation: onNavigateStation,
            onExpandChanged: onSheetExpandChanged,
          ),
        if (floatingSnackbar != null)
          ValueListenableBuilder<double>(
            valueListenable: sheetHeightNotifier,
            builder: (context, sheetHeight, child) => Positioned(
              left: 16,
              right: 16,
              bottom: (discovery.isListView || filteredStations.isEmpty)
                  ? 16
                  : sheetHeight + 12,
              child: Center(child: child!),
            ),
            child: floatingSnackbar,
          ),
        if (discovery.isListView)
          Positioned(
            right: pad.right + 16,
            bottom: 16,
            child: MapBackToMapFab(onTap: () => discovery.setListView(false)),
          ),
      ],
    );
  }
}
