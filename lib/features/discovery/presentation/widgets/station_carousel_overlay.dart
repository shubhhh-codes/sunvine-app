import 'package:material_ui/material_ui.dart';

import '../../data/prototype_stations.dart';
import 'station_card.dart';

class StationCarouselOverlay extends StatefulWidget {
  const StationCarouselOverlay({
    required this.stations,
    required this.selectedStationId,
    required this.cardHeight,
    required this.onPageChanged,
    required this.onOpenStation,
    required this.onNavigateStation,
    super.key,
  });

  final List<PrototypeStation> stations;
  final String selectedStationId;
  final double cardHeight;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<PrototypeStation> onOpenStation;
  final ValueChanged<PrototypeStation> onNavigateStation;

  @override
  State<StationCarouselOverlay> createState() => _StationCarouselOverlayState();
}

class _StationCarouselOverlayState extends State<StationCarouselOverlay> {
  PageController? _controller;
  double _fraction = 0.88;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final width = MediaQuery.sizeOf(context).width;
    final target = width > 600 ? (460 / width).clamp(0.45, 0.88) : 0.88;
    if (_controller == null || (_fraction - target).abs() > 0.01) {
      final initial = widget.stations
          .indexWhere((s) => s.id == widget.selectedStationId)
          .clamp(0, (widget.stations.length - 1).clamp(0, 999));
      final page = _controller?.hasClients == true
          ? (_controller!.page?.round() ?? initial)
          : initial;
      _controller?.dispose();
      _fraction = target;
      _controller = PageController(initialPage: page, viewportFraction: target);
    }
  }

  @override
  void didUpdateWidget(covariant StationCarouselOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedStationId != widget.selectedStationId) {
      final idx = widget.stations.indexWhere(
        (s) => s.id == widget.selectedStationId,
      );
      final ctrl = _controller;
      if (idx >= 0 && ctrl != null && ctrl.hasClients) {
        if (ctrl.page?.round() != idx) {
          ctrl.animateToPage(
            idx,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
          );
        }
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = _controller!;
    return SizedBox(
      height: widget.cardHeight,
      width: double.infinity,
      child: PageView.builder(
        controller: ctrl,
        allowImplicitScrolling: true,
        itemCount: widget.stations.length,
        onPageChanged: widget.onPageChanged,
        itemBuilder: (context, i) => AnimatedBuilder(
          animation: ctrl,
          builder: (context, child) {
            final page = ctrl.hasClients && ctrl.position.haveDimensions
                ? (ctrl.page ?? ctrl.initialPage.toDouble())
                : ctrl.initialPage.toDouble();
            final delta = (page - i).abs().clamp(0.0, 1.0);
            final scale = 1.0 - (delta * 0.06);
            return Transform.scale(
              scale: scale,
              alignment: Alignment.bottomCenter,
              child: child,
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: StationCard(
                station: widget.stations[i],
                onTap: () => widget.onOpenStation(widget.stations[i]),
                onNavigate: () => widget.onNavigateStation(widget.stations[i]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
