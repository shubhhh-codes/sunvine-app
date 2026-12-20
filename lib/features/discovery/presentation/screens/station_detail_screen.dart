import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../shared/widgets/sunvine_widgets.dart';
import '../../data/prototype_stations.dart';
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
                      StationChargerTab(chargers: widget.station.chargers),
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
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                children: [
                  if (widget.station.isSunvineOwned) ...[
                    Expanded(
                      child: PrimaryButton(
                        label: 'Start Charging (Prototype)',
                        onPressed: () => ScaffoldMessenger.of(context)
                            .showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Prototype: Select connector gun to simulate charge start.',
                                ),
                              ),
                            ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      height: 52,
                      child: FilledButton.icon(
                        onPressed: () => Navigator.of(context).pop(true),
                        style: FilledButton.styleFrom(
                          backgroundColor: SunvineColors.navy,
                          foregroundColor: SunvineColors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(Icons.navigation_rounded, size: 18),
                        label: const Text(
                          'Go',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ] else
                    Expanded(
                      child: PrimaryButton(
                        label: 'Navigate to Station',
                        onPressed: () => Navigator.of(context).pop(true),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBanner(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0D1B3E), Color(0xFF1E3A8A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  StationCircleIconButton(
                    icon: Icons.arrow_back_rounded,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  const Spacer(),
                  StationCircleIconButton(
                    icon: Icons.share_rounded,
                    onTap: () {},
                  ),
                  const SizedBox(width: 8),
                  StationCircleIconButton(
                    icon: Icons.bookmark_border_rounded,
                    onTap: () {},
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                widget.station.isSunvineOwned
                    ? 'Sunvine Network Charger'
                    : 'Partner Discovery Station',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Tap-to-charge & live tariff snapshot',
                style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStationSummary() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.station.name,
                  style: TextStyle(
                    color: SunvinePalette.of(context).textPrimary,
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const StatusBadge(label: 'New', isSuccess: true),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: const Color(0xFFE9E7E0),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: SunvineColors.border),
                ),
                child: const Icon(
                  Icons.location_on_rounded,
                  color: SunvineColors.success,
                  size: 34,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.station.address,
                      style: TextStyle(
                        color: SunvinePalette.of(context).textSecondary,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: const [
                        StationMiniPill(
                          icon: Icons.access_time,
                          label: 'Available',
                        ),
                        StationMiniPill(
                          icon: Icons.schedule,
                          label: '24 Hours',
                        ),
                        StationMiniPill(icon: Icons.public, label: 'Public'),
                      ],
                    ),
                  ],
                ),
              ),
            ],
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
