import 'package:flutter_map/flutter_map.dart' as osm;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:latlong2/latlong.dart' as latlong;
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../data/prototype_stations.dart';
import '../widgets/map_canvas.dart';
import '../widgets/map_home_overlays.dart';
import '../widgets/map_right_fabs.dart';
import '../widgets/station_card.dart';
import 'station_detail_screen.dart';

class MapHomeScreen extends StatefulWidget {
  const MapHomeScreen({super.key});

  @override
  State<MapHomeScreen> createState() => _MapHomeScreenState();
}

class _MapHomeScreenState extends State<MapHomeScreen> {
  final PageController _carouselController = PageController(
    viewportFraction: 0.88,
  );
  final osm.MapController _osmController = osm.MapController();
  GoogleMapController? _mapController;
  String _selectedVehicle = '2-Wheeler';
  bool _onlyAvailable = true;
  bool _onlyFast = false;
  bool _onlySunvineOwned = false;
  bool _isListView = false;
  String _selectedStationId = prototypeStations.first.id;

  @override
  void dispose() {
    _carouselController.dispose();
    _osmController.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  void _openStation(PrototypeStation station) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StationDetailScreen(station: station),
      ),
    );
  }

  void _focusStation(PrototypeStation station) {
    setState(() => _selectedStationId = station.id);
    if (useOpenStreetMap) {
      _osmController.move(
        latlong.LatLng(station.latitude, station.longitude),
        14.4,
      );
      return;
    }
    _mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(
        LatLng(station.latitude, station.longitude),
        14.4,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = prototypeStations.where((s) {
      if (_onlyAvailable && !s.available) return false;
      if (_onlyFast && !s.connectors.contains('DC')) return false;
      if (_onlySunvineOwned && !s.isSunvineOwned) return false;
      return true;
    }).toList();
    final screenWidth = MediaQuery.of(context).size.width;
    final cardHeight = (MediaQuery.of(context).size.height * 0.21).clamp(
      152.0,
      174.0,
    );

    return Scaffold(
      body: Stack(
        children: [
          if (_isListView)
            _buildListView(filtered)
          else
            PrototypeMapCanvas(
              stations: filtered,
              selectedStationId: _selectedStationId,
              osmController: _osmController,
              onMapCreated: (controller) => _mapController = controller,
              onSelectStation: (s) {
                _focusStation(s);
                final idx = filtered.indexOf(s);
                if (idx >= 0 && _carouselController.hasClients) {
                  _carouselController.animateToPage(
                    idx,
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOut,
                  );
                }
              },
            ),
          if (!_isListView)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: MapTopOverlay(
                selectedVehicle: _selectedVehicle,
                onlyAvailable: _onlyAvailable,
                onlyFast: _onlyFast,
                onlySunvineOwned: _onlySunvineOwned,
                onVehicleChanged: (v) => setState(() => _selectedVehicle = v),
                onToggleAvailable: () =>
                    setState(() => _onlyAvailable = !_onlyAvailable),
                onToggleFast: () => setState(() => _onlyFast = !_onlyFast),
                onToggleSunvineOwned: () =>
                    setState(() => _onlySunvineOwned = !_onlySunvineOwned),
              ),
            ),
          if (!_isListView)
            Positioned(
              left: 14,
              bottom: cardHeight + 22,
              child: Material(
                color: SunvineColors.canvas,
                borderRadius: BorderRadius.circular(14),
                elevation: 3,
                child: InkWell(
                  onTap: () {
                    if (useOpenStreetMap) {
                      _osmController.move(
                        const latlong.LatLng(
                          prototypeUserLat,
                          prototypeUserLng,
                        ),
                        13.8,
                      );
                      return;
                    }
                    _mapController?.animateCamera(
                      CameraUpdate.newLatLngZoom(
                        const LatLng(prototypeUserLat, prototypeUserLng),
                        13.8,
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(14),
                  child: const SizedBox(
                    width: 46,
                    height: 46,
                    child: Icon(
                      Icons.my_location_rounded,
                      color: SunvineColors.navy,
                    ),
                  ),
                ),
              ),
            ),
          if (!_isListView)
            Positioned(
              right: 14,
              bottom: cardHeight + 22,
              child: MapRightFabs(
                onListTap: () => setState(() => _isListView = true),
              ),
            ),
          if (!_isListView && filtered.isNotEmpty)
            Positioned(
              left: 0,
              right: 0,
              bottom: 12,
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: screenWidth > 600 ? 520 : screenWidth,
                  ),
                  child: SizedBox(
                    height: cardHeight,
                    child: PageView.builder(
                      controller: _carouselController,
                      itemCount: filtered.length,
                      onPageChanged: (i) => _focusStation(filtered[i]),
                      itemBuilder: (context, i) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: StationCard(
                          station: filtered[i],
                          onTap: () => _openStation(filtered[i]),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          if (_isListView)
            Positioned(
              right: 16,
              bottom: 16,
              child: FloatingActionButton.extended(
                onPressed: () => setState(() => _isListView = false),
                backgroundColor: SunvineColors.navy,
                foregroundColor: SunvineColors.primary,
                icon: const Icon(Icons.map_outlined),
                label: const Text(
                  'Map',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildListView(List<PrototypeStation> stations) {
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
                      onPressed: () => setState(() => _isListView = false),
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
                    onTap: () => _openStation(stations[i]),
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
