import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../data/prototype_stations.dart';
import '../controllers/map_discovery_controller.dart';
import 'map_home_overlays.dart';
import 'map_layout_breakpoints.dart';
import 'map_right_fabs.dart';
import 'station_card.dart';

class MapLayoutExpanded extends StatefulWidget {
  const MapLayoutExpanded({
    required this.mapWidget,
    required this.discovery,
    required this.filteredStations,
    required this.layout,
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
  final MapLayoutInfo layout;
  final bool isNavigating;
  final VoidCallback onLocateTap;
  final ValueChanged<PrototypeStation> onSelectStation;
  final ValueChanged<PrototypeStation> onOpenStation;
  final ValueChanged<PrototypeStation> onNavigateStation;
  final Widget? floatingSnackbar;

  @override
  State<MapLayoutExpanded> createState() => _MapLayoutExpandedState();
}

class _MapLayoutExpandedState extends State<MapLayoutExpanded> {
  final ScrollController _listController = ScrollController();

  @override
  void didUpdateWidget(covariant MapLayoutExpanded oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.discovery.selectedStationId !=
        widget.discovery.selectedStationId) {
      final idx = widget.filteredStations.indexWhere(
        (s) => s.id == widget.discovery.selectedStationId,
      );
      if (idx >= 0 && _listController.hasClients) {
        final targetOffset = (idx * 104.0).clamp(
          0.0,
          _listController.position.maxScrollExtent,
        );
        _listController.animateTo(
          targetOffset,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOut,
        );
      }
    }
  }

  @override
  void dispose() {
    _listController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hinge = widget.layout.verticalHinge;
    final panelWidth = hinge != null
        ? hinge.left.clamp(260.0, widget.layout.sidePanelWidth)
        : widget.layout.sidePanelWidth;
    final hingeGap = hinge != null ? hinge.width : 0.0;
    final pad = MediaQuery.paddingOf(context);

    return Stack(
      children: [
        // Full-bleed map; left mapPadding shifts camera center & logo into visible area.
        Positioned.fill(child: widget.mapWidget),
        Positioned(
          top: 0,
          bottom: 0,
          left: 0,
          width: panelWidth,
          child: Material(
            color: SunvinePalette.of(context).surface,
            elevation: 4,
            child: Column(
              children: [
                MapTopOverlay(
                  showScrim: false,
                  selectedVehicle: widget.discovery.selectedVehicle,
                  onlyAvailable: widget.discovery.onlyAvailable,
                  onlyFast: widget.discovery.onlyFast,
                  onlySunvineOwned: widget.discovery.onlySunvineOwned,
                  availableCount: widget.discovery.availableCount,
                  fastCount: widget.discovery.fastCount,
                  sunvineCount: widget.discovery.sunvineCount,
                  onVehicleChanged: widget.discovery.setVehicle,
                  onToggleAvailable: widget.discovery.toggleAvailable,
                  onToggleFast: widget.discovery.toggleFast,
                  onToggleSunvineOwned: widget.discovery.toggleSunvineOwned,
                ),
                const Divider(height: 1, color: SunvineColors.border),
                Expanded(
                  child: ListView.separated(
                    controller: _listController,
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
                    itemCount: widget.filteredStations.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final station = widget.filteredStations[i];
                      final isSelected =
                          station.id == widget.discovery.selectedStationId;
                      if (isSelected) {
                        return StationCardFull(
                          station: station,
                          selected: true,
                          onTap: () => widget.onSelectStation(station),
                          onNavigate: () => widget.onNavigateStation(station),
                          onStart: () => widget.onOpenStation(station),
                        );
                      }
                      return StationRowCompact(
                        station: station,
                        selected: false,
                        showEta: true,
                        onTap: () => widget.onSelectStation(station),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
        if (!widget.isNavigating)
          Positioned(
            right: pad.right + 16,
            bottom: pad.bottom + 16,
            child: MapRightFabs(
              showListButton: false,
              onLocateTap: widget.onLocateTap,
              onListTap: () {},
            ),
          ),
        if (widget.floatingSnackbar != null)
          Positioned(
            left: panelWidth + hingeGap + 16,
            right: 16,
            bottom: pad.bottom + 16,
            child: Center(child: widget.floatingSnackbar!),
          ),
      ],
    );
  }
}
