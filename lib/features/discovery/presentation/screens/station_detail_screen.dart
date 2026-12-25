import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/platform/sunvine_platform_bridge.dart';
import '../../../../shared/widgets/sunvine_widgets.dart';
import '../../../charging/presentation/qr_scanner_screen.dart';
import '../../data/prototype_stations.dart';
import '../widgets/station_detail_bottom_bar.dart';
import '../widgets/station_detail_tabs.dart';

class StationDetailScreen extends StatefulWidget {
  const StationDetailScreen({required this.station, super.key});

  final PrototypeStation station;

  @override
  State<StationDetailScreen> createState() => _StationDetailScreenState();
}

class _StationDetailScreenState extends State<StationDetailScreen> {
  int _tabIndex = 0;
  int _nearbyFilter = 1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          _buildTopBanner(context),
          Expanded(
            child: SingleChildScrollView(
              child: ResponsiveContent(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildStationSummary(),
                    const SizedBox(height: 12),
                    _buildTabBar(),
                    if (_tabIndex == 0)
                      widget.station.chargers.isEmpty
                          ? Padding(
                              padding: const EdgeInsets.all(16),
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: SunvinePalette.of(context).surface,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: SunvinePalette.of(context).border,
                                  ),
                                ),
                                child: Text(
                                  widget.station.isSunvineOwned
                                      ? 'Charger gun details are loading.'
                                      : 'External public station — live connector telemetry is not available. Use Directions below to navigate via Google Maps.',
                                  style: TextStyle(
                                    color: SunvinePalette.of(context)
                                        .textSecondary,
                                    fontSize: 13.5,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            )
                          : Column(
                              children: [
                                StationChargerTab(
                                  chargers: widget.station.chargers,
                                ),
                                const StationAmenitiesGrid(),
                              ],
                            ),
                    if (_tabIndex == 1)
                      StationDetailsTab(
                        fullAddress: widget.station.fullAddress,
                        nearbyFilter: _nearbyFilter,
                        onSelectNearby: (i) =>
                            setState(() => _nearbyFilter = i),
                      ),
                    if (_tabIndex == 2)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 28),
                        child: Center(
                          child: EmptyStateView(
                            icon: Icons.rate_review_outlined,
                            title: 'No reviews found',
                            subtitle:
                                'Be the first to review this charging station.',
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          StationDetailBottomBar(
            isSunvineOwned: widget.station.isSunvineOwned,
            onStart: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const QrScannerScreen()),
            ),
            onDirections: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBanner(BuildContext context) {
    final p = SunvinePalette.of(context);
    return Container(
      width: double.infinity,
      color: p.surface,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: SizedBox(
            height: 164,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  height: 144,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: SunvineColors.navy,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Stack(
                    children: [
                      Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.ev_station_rounded,
                              color: SunvineColors.primary,
                              size: 40,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              widget.station.isSunvineOwned
                                  ? 'Sunvine Network Charger'
                                  : 'Public EV Station (Discovery)',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        top: 10,
                        left: 10,
                        child: StationCircleIconButton(
                          icon: Icons.arrow_back_rounded,
                          onTap: () => Navigator.of(context).pop(),
                        ),
                      ),
                      Positioned(
                        top: 10,
                        right: 10,
                        child: StationCircleIconButton(
                          icon: Icons.share_rounded,
                          onTap: () => SunvinePlatformBridge.shareText(
                            widget.station.name,
                            '${widget.station.name}\n${widget.station.fullAddress}\nhttps://www.google.com/maps/search/?api=1&query=${widget.station.latitude},${widget.station.longitude}',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: 14,
                  bottom: 0,
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: SunvineColors.navy,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: p.surface, width: 2.5),
                    ),
                    child: Icon(
                      widget.station.isSunvineOwned
                          ? Icons.bolt_rounded
                          : Icons.ev_station_rounded,
                      color: SunvineColors.primary,
                      size: 24,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStationSummary() {
    final p = SunvinePalette.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.station.name,
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: widget.station.isSunvineOwned
                      ? SunvineColors.primary
                      : SunvineColors.electricBlue,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  widget.station.isSunvineOwned
                      ? (widget.station.open247
                            ? '${widget.station.distanceKm} • Open 24 hours'
                            : widget.station.distanceKm)
                      : '${widget.station.distanceKm} • Public Station (Directions only)',
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            widget.station.fullAddress,
            style: TextStyle(color: p.textSecondary, fontSize: 12.5),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    const tabs = ['Charger', 'Details', 'Reviews'];
    return Row(
      children: List.generate(tabs.length, (i) {
        final active = i == _tabIndex;
        return Expanded(
          child: InkWell(
            onTap: () => setState(() => _tabIndex = i),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: active
                        ? SunvineColors.primary
                        : SunvinePalette.of(context).border,
                    width: active ? 2.5 : 1,
                  ),
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                tabs[i],
                style: TextStyle(
                  color: active
                      ? SunvineColors.primary
                      : SunvinePalette.of(context).textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
