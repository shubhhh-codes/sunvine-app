import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

import '../../data/prototype_stations.dart';
import 'station_card.dart';
import 'station_card_metrics.dart';

class SheetMorphContent extends StatelessWidget {
  const SheetMorphContent({
    required this.stations,
    required this.selectedStationId,
    required this.peekCardHeight,
    required this.selectedCardKey,
    required this.expandedContentKey,
    required this.viewportFraction,
    required this.expandProgress,
    required this.pageController,
    required this.onPageChanged,
    required this.onSelectStation,
    required this.onOpenStation,
    required this.onNavigateStation,
    super.key,
  });

  final List<PrototypeStation> stations;
  final String selectedStationId;
  final double peekCardHeight;
  final GlobalKey selectedCardKey;
  final GlobalKey expandedContentKey;
  final double viewportFraction;
  final double expandProgress;
  final PageController? pageController;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<PrototypeStation> onSelectStation;
  final ValueChanged<PrototypeStation> onOpenStation;
  final ValueChanged<PrototypeStation> onNavigateStation;

  @override
  Widget build(BuildContext context) {
    final t = expandProgress.clamp(0.0, 1.0);
    final screenW = MediaQuery.sizeOf(context).width.clamp(0.0, 480.0);
    final peekSideInset = ((screenW * (1.0 - viewportFraction)) / 2) + 6.0;
    final horizontalPad = lerpDouble(peekSideInset, 16.0, t) ?? 16.0;
    final peekOpacity = (1.0 - (t / 0.14)).clamp(0.0, 1.0);

    final selected = stations.firstWhere(
      (s) => s.id == selectedStationId,
      orElse: () => stations.first,
    );
    final rest = stations.where((s) => s.id != selected.id).toList();

    return Stack(
      alignment: Alignment.topCenter,
      children: [
        Offstage(
          offstage: peekOpacity <= 0.0,
          child: IgnorePointer(
            ignoring: t > 0.02,
            child: Opacity(opacity: peekOpacity, child: _buildPeekCarousel()),
          ),
        ),
        if (t > 0.0)
          Padding(
            padding: EdgeInsets.fromLTRB(horizontalPad, 0, horizontalPad, 8),
            child: Column(
              key: expandedContentKey,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 280),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      transitionBuilder: (child, animation) {
                        final slide = Tween<Offset>(
                          begin: const Offset(0, 0.12),
                          end: Offset.zero,
                        ).animate(animation);
                        return FadeTransition(
                          opacity: animation,
                          child: SlideTransition(position: slide, child: child),
                        );
                      },
                      child: KeyedSubtree(
                        key: ValueKey(selected.id),
                        child: _MorphingSelectedCard(
                          station: selected,
                          progress: t,
                          onTap: () => onOpenStation(selected),
                          onNavigate: () => onNavigateStation(selected),
                          onStart: () => onOpenStation(selected),
                        ),
                      ),
                    ),
                  ),
                ),
                ClipRect(
                  child: Align(
                    alignment: Alignment.topCenter,
                    heightFactor: t,
                    child: Opacity(
                      opacity: ((t - 0.15) / 0.85).clamp(0.0, 1.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (final station in rest) ...[
                            const SizedBox(height: 10),
                            Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 480,
                                ),
                                child: StationRowCompact(
                                  station: station,
                                  selected: false,
                                  showEta: true,
                                  onTap: () => onSelectStation(station),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildPeekCarousel() {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: SizedBox(
          height: peekCardHeight,
          child: ClipRect(
            child: PageView.builder(
              controller: pageController,
              clipBehavior: Clip.hardEdge,
              allowImplicitScrolling: true,
              itemCount: stations.length,
              onPageChanged: onPageChanged,
              itemBuilder: (context, i) {
                final isSelected = stations[i].id == selectedStationId;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: StationRowCompact(
                      key: isSelected ? selectedCardKey : null,
                      station: stations[i],
                      selected: isSelected,
                      onTap: () => onOpenStation(stations[i]),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _MorphingSelectedCard extends StatelessWidget {
  const _MorphingSelectedCard({
    required this.station,
    required this.progress,
    required this.onTap,
    required this.onNavigate,
    required this.onStart,
  });

  final PrototypeStation station;
  final double progress;
  final VoidCallback onTap;
  final VoidCallback onNavigate;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final revealOpacity = ((progress - 0.1) / 0.9).clamp(0.0, 1.0);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        StationRowCompact(
          station: station,
          selected: true,
          showEta: progress > 0.3,
          onTap: onTap,
        ),
        ClipRect(
          child: Align(
            alignment: Alignment.topCenter,
            heightFactor: progress,
            child: Opacity(
              opacity: revealOpacity,
              child: Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        for (final charger in station.chargers)
                          StationConnectorChip(
                            type: charger.type,
                            powerKw: charger.powerKw,
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    StationCardActions(
                      canStart: station.status != StationStatus.offline,
                      onNavigate: onNavigate,
                      onStart: onStart,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
