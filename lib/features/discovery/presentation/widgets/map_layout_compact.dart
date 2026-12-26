import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../charging/presentation/qr_scanner_screen.dart';
import '../../data/prototype_stations.dart';
import '../controllers/map_discovery_controller.dart';
import 'map_home_controls.dart';
import 'map_home_overlays.dart';
import 'nawgati_station_preview_card.dart';
import 'nearby_stations_list.dart';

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
    this.onSearchTap,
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
  final VoidCallback? onSearchTap;
  final ValueChanged<bool>? onSheetExpandChanged;

  @override
  Widget build(BuildContext context) {
    final p = SunvinePalette.of(context);
    final pad = MediaQuery.paddingOf(context);
    final stage = discovery.flowStage;

    if (stage == MapFlowStage.list) {
      return NearbyStationsListView(
        stations: filteredStations,
        mapWidget: mapWidget,
        onBack: discovery.popFlowStage,
        onOpenStation: onSelectStation,
        onNavigateStation: onNavigateStation,
      );
    }

    final selectedStation = filteredStations
        .where((s) => s.id == discovery.selectedStationId)
        .firstOrNull;

    return Stack(
      children: [
        mapWidget,
        if (stage == MapFlowStage.home && !isNavigating) ...[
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
              onSearchTap: onSearchTap,
            ),
          ),
          Positioned(
            left: pad.left + 16,
            right: pad.right + 16,
            bottom: 86,
            child: Row(
              children: [
                const SizedBox(width: 44),
                Expanded(
                  child: Center(
                    child: ChargeNowPill(
                      onTap: () {
                        discovery.openListStage();
                        if (discovery.allStations.isEmpty) {
                          discovery.loadRemoteStations(
                            lat: discovery.cameraTarget.latitude,
                            lng: discovery.cameraTarget.longitude,
                          );
                        }
                      },
                    ),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    MapCircleBtn(
                      icon: Icons.qr_code_scanner_rounded,
                      tooltip: 'Scan QR',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const QrScannerScreen(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    MapCircleBtn(
                      icon: Icons.my_location_rounded,
                      tooltip: 'My location',
                      onTap: onLocateTap,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: DockedSearchCard(onTap: onSearchTap),
          ),
        ],
        if (stage == MapFlowStage.detail && !isNavigating) ...[
          Positioned(
            top: pad.top + 10,
            left: 14,
            child: MapCircleBtn(
              icon: Icons.arrow_back_rounded,
              tooltip: 'Back',
              onTap: discovery.popFlowStage,
            ),
          ),
          if (selectedStation != null)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: NawgatiStationPreviewCard(
                station: selectedStation,
                onTapCard: () => onOpenStation(selectedStation),
                onDirections: () => onNavigateStation(selectedStation),
                onStartCharging: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const QrScannerScreen(),
                  ),
                ),
              ),
            )
          else
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: p.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: p.border),
                ),
                child: Text(
                  'No station selected.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: p.textSecondary),
                ),
              ),
            ),
        ],
        if (floatingSnackbar != null)
          Positioned(
            left: 16,
            right: 16,
            bottom: stage == MapFlowStage.home ? 86 : 190,
            child: Center(child: floatingSnackbar!),
          ),
      ],
    );
  }
}
