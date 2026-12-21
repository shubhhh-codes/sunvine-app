import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_tokens.dart';
import '../../discovery/data/prototype_stations.dart';
import '../../discovery/presentation/controllers/map_discovery_controller.dart';
import '../../discovery/presentation/screens/station_detail_screen.dart';
import '../../discovery/presentation/widgets/map_canvas.dart';

class TripsScreen extends StatefulWidget {
  const TripsScreen({super.key});

  @override
  State<TripsScreen> createState() => _TripsScreenState();
}

class _TripsScreenState extends State<TripsScreen> {
  String _query = '';
  String? _selectedStationId;

  @override
  Widget build(BuildContext context) {
    final discovery = MapDiscoveryScope.of(context);
    final p = SunvinePalette.of(context);

    return AnimatedBuilder(
      animation: discovery,
      builder: (context, _) {
        final liveStations = discovery.filteredStations
            .where((s) => s.isSunvineOwned)
            .toList();
        final filtered = liveStations.where((s) {
          if (_query.isEmpty) return true;
          final q = _query.toLowerCase();
          return s.name.toLowerCase().contains(q) ||
              s.address.toLowerCase().contains(q);
        }).toList();
        final selectedId =
            _selectedStationId ??
            (filtered.isNotEmpty ? filtered.first.id : null);

        return Scaffold(
          body: Column(
            children: [
              Expanded(
                child: Stack(
                  children: [
                    PrototypeMapCanvas(
                      stations: filtered,
                      selectedStationId: selectedId ?? '',
                      onSelectStation: (id) =>
                          setState(() => _selectedStationId = id.id),
                    ),
                    Positioned(
                      top: MediaQuery.of(context).padding.top + 12,
                      left: 16,
                      right: 16,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: p.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: p.border),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.alt_route_rounded,
                              color: SunvineColors.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${filtered.length} Sunvine Corridor Stops',
                                style: TextStyle(
                                  color: p.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: discovery.loadRemoteStations,
                              icon: const Icon(Icons.refresh_rounded, size: 20),
                              visualDensity: VisualDensity.compact,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                decoration: BoxDecoration(
                  color: p.surface,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(SunvineRadii.sheet),
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x18000712),
                      blurRadius: 12,
                      offset: Offset(0, -4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Plan your next trip',
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      onChanged: (v) => setState(() => _query = v.trim()),
                      decoration: InputDecoration(
                        hintText: 'Search city or hub along your route',
                        prefixIcon: const Icon(Icons.search_rounded),
                        filled: true,
                        fillColor: p.surfaceMuted,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 82,
                      child: filtered.isEmpty
                          ? Center(
                              child: Text(
                                'No matching Sunvine hubs found.',
                                style: TextStyle(color: p.textSecondary),
                              ),
                            )
                          : ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: filtered.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(width: 10),
                              itemBuilder: (context, index) {
                                final s = filtered[index];
                                return _TripStopChip(
                                  station: s,
                                  onTap: () => Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) =>
                                          StationDetailScreen(station: s),
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TripStopChip extends StatelessWidget {
  const _TripStopChip({required this.station, required this.onTap});

  final PrototypeStation station;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = SunvinePalette.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 210,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: p.surfaceMuted,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: p.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              station.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: p.textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${station.freePorts}/${station.totalPorts} free • ${station.pricePerKwh}',
              style: TextStyle(color: p.textSecondary, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
