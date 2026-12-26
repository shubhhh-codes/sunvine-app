import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_tokens.dart';
import '../../discovery/presentation/controllers/map_discovery_controller.dart';
import '../../discovery/presentation/screens/station_detail_screen.dart';
import 'widgets/trips_corridor_cards.dart';

class TripsScreen extends StatefulWidget {
  const TripsScreen({super.key});

  @override
  State<TripsScreen> createState() => _TripsScreenState();
}

class _TripsScreenState extends State<TripsScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final discovery = MapDiscoveryScope.of(context);
    final p = SunvinePalette.of(context);
    final sunvineStops = discovery.allStations
        .where((s) => s.isSunvineOwned)
        .where(
          (s) =>
              _query.isEmpty ||
              s.name.toLowerCase().contains(_query.toLowerCase()) ||
              s.address.toLowerCase().contains(_query.toLowerCase()),
        )
        .toList();

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Trips',
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Live Sunvine corridor stops',
                style: TextStyle(color: p.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: p.surface,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: p.border),
                ),
                child: TextField(
                  onChanged: (v) => setState(() => _query = v.trim()),
                  decoration: InputDecoration(
                    hintText: 'Search city or highway hub...',
                    hintStyle: TextStyle(
                      color: p.textSecondary,
                      fontSize: 13.5,
                    ),
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      color: p.textSecondary,
                      size: 20,
                    ),
                    border: InputBorder.none,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Text(
                    'Corridor Stops (${sunvineStops.length})',
                    style: TextStyle(
                      color: p.textPrimary,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: discovery.loadRemoteStations,
                    icon: Icon(Icons.refresh_rounded, color: p.textPrimary),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (discovery.loadingStations)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (sunvineStops.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: p.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: p.border),
                  ),
                  child: Text(
                    discovery.stationsError ?? 'No live Sunvine highway hubs found yet. Pull or tap refresh once connected to backend.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: p.textSecondary, fontSize: 13),
                  ),
                )
              else
                for (var i = 0; i < sunvineStops.length; i++) ...[
                  CorridorCard(
                    route: sunvineStops[i].name,
                    meta:
                        '${sunvineStops[i].distanceKm} • ${sunvineStops[i].maxKw} kW • ${sunvineStops[i].pricePerKwh}',
                    stopName: sunvineStops[i].address,
                    chargerCount: sunvineStops[i].totalPorts,
                    selected: i == 0,
                    fromCity: 'You',
                    toCity: '${sunvineStops[i].freePorts} free',
                    onViewStops: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            StationDetailScreen(station: sunvineStops[i]),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
            ],
          ),
        ),
      ),
    );
  }
}
