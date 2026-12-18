import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../data/prototype_stations.dart';
import '../controllers/navigation_controller.dart';
import 'navigation_banner.dart';
import 'station_card.dart';

class NavigationOverlay extends StatelessWidget {
  const NavigationOverlay({
    required this.controller,
    required this.onRecenter,
    required this.onExit,
    super.key,
  });

  final NavigationSessionController controller;
  final VoidCallback onRecenter;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    final station = controller.activeStation!;
    return Stack(
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: NavigationTurnBanner(
            step: controller.currentStep,
            distanceToTurnMeters: controller.distanceToTurnMeters,
            arrived: controller.arrived,
            stationName: station.name,
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: NavigationBottomPanel(
            station: station,
            remainingMeters: controller.remainingMeters,
            remainingSeconds: controller.remainingSeconds,
            isFollowingUser: controller.isFollowingUser,
            onRecenter: onRecenter,
            onExit: onExit,
          ),
        ),
      ],
    );
  }
}

class NearbyStationsListView extends StatelessWidget {
  const NearbyStationsListView({
    required this.stations,
    required this.onBack,
    required this.onOpenStation,
    required this.onNavigateStation,
    super.key,
  });

  final List<PrototypeStation> stations;
  final VoidCallback onBack;
  final ValueChanged<PrototypeStation> onOpenStation;
  final ValueChanged<PrototypeStation> onNavigateStation;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: onBack,
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                    const Expanded(
                      child: Text(
                        'Nearby Stations',
                        style: TextStyle(
                          color: SunvineColors.navy,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 84),
                  itemCount: stations.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 14),
                  itemBuilder: (context, i) => StationCard(
                    station: stations[i],
                    onTap: () => onOpenStation(stations[i]),
                    onNavigate: () => onNavigateStation(stations[i]),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RouteLoadingOverlay extends StatelessWidget {
  const RouteLoadingOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: ColoredBox(
        color: const Color(0x33000712),
        child: Center(
          child: Material(
            color: SunvineColors.navy,
            borderRadius: BorderRadius.circular(14),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: SunvineColors.primary,
                    ),
                  ),
                  SizedBox(width: 12),
                  Text(
                    'Calculating route...',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class MapBackToMapFab extends StatelessWidget {
  const MapBackToMapFab({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: onTap,
      backgroundColor: SunvineColors.navy,
      foregroundColor: SunvineColors.primary,
      icon: const Icon(Icons.map_outlined),
      label: const Text('Map', style: TextStyle(fontWeight: FontWeight.w700)),
    );
  }
}

class MyLocationFab extends StatelessWidget {
  const MyLocationFab({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: SunvineColors.canvas,
      borderRadius: BorderRadius.circular(14),
      elevation: 3,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: const SizedBox(
          width: 46,
          height: 46,
          child: Icon(Icons.my_location_rounded, color: SunvineColors.navy),
        ),
      ),
    );
  }
}

class StationCarouselOverlay extends StatelessWidget {
  const StationCarouselOverlay({
    required this.stations,
    required this.controller,
    required this.cardHeight,
    required this.onPageChanged,
    required this.onOpenStation,
    required this.onNavigateStation,
    super.key,
  });

  final List<PrototypeStation> stations;
  final PageController controller;
  final double cardHeight;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<PrototypeStation> onOpenStation;
  final ValueChanged<PrototypeStation> onNavigateStation;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: screenWidth > 600 ? 520 : screenWidth,
        ),
        child: SizedBox(
          height: cardHeight,
          child: PageView.builder(
            controller: controller,
            itemCount: stations.length,
            onPageChanged: onPageChanged,
            itemBuilder: (context, i) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: StationCard(
                station: stations[i],
                onTap: () => onOpenStation(stations[i]),
                onNavigate: () => onNavigateStation(stations[i]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
