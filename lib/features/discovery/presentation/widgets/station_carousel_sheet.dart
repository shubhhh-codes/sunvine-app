import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../data/prototype_stations.dart';
import 'station_sheet_views.dart';

class StationCarouselSheet extends StatefulWidget {
  const StationCarouselSheet({
    required this.stations,
    required this.selectedStationId,
    required this.sheetHeightNotifier,
    required this.peekHeightNotifier,
    required this.onPageChanged,
    required this.onSelectStation,
    required this.onOpenStation,
    required this.onNavigateStation,
    this.onExpandChanged,
    super.key,
  });

  final List<PrototypeStation> stations;
  final String selectedStationId;
  final ValueNotifier<double> sheetHeightNotifier;
  final ValueNotifier<double> peekHeightNotifier;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<PrototypeStation> onSelectStation;
  final ValueChanged<PrototypeStation> onOpenStation;
  final ValueChanged<PrototypeStation> onNavigateStation;
  final ValueChanged<bool>? onExpandChanged;

  @override
  State<StationCarouselSheet> createState() => _StationCarouselSheetState();
}

class _StationCarouselSheetState extends State<StationCarouselSheet> {
  final DraggableScrollableController _sheetController =
      DraggableScrollableController();
  final ValueNotifier<double> _expandProgressNotifier = ValueNotifier<double>(
    0.0,
  );
  final GlobalKey _selectedCardKey = GlobalKey();
  final GlobalKey _expandedContentKey = GlobalKey();
  PageController? _pageController;
  double _fraction = 0.90;
  double _lastMaxHeight = 0;
  double _peekFraction = 0.20;
  double _expandedFraction = 0.62;
  double _measuredCardHeight = 108.0;
  double? _measuredExpandedHeight;
  int _lastStationCount = 0;
  bool _wasExpanded = false;

  @override
  void initState() {
    super.initState();
    _sheetController.addListener(_syncSheetHeight);
  }

  void _syncSheetHeight() {
    if (_lastMaxHeight <= 0 || !_sheetController.isAttached) return;
    final size = _sheetController.size;
    final nextHeight = size * _lastMaxHeight;
    final span = (_expandedFraction - _peekFraction).clamp(0.05, 1.0);
    final progress = ((size - _peekFraction) / span).clamp(0.0, 1.0);
    void apply() {
      if (!mounted) return;
      widget.sheetHeightNotifier.value = nextHeight;
      if ((progress - _expandProgressNotifier.value).abs() > 0.005) {
        _expandProgressNotifier.value = progress;
      }
      final isExpanded = progress > 0.5;
      if (isExpanded != _wasExpanded) {
        _wasExpanded = isExpanded;
        widget.onExpandChanged?.call(isExpanded);
      }
    }

    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) => apply());
    } else {
      apply();
    }
  }

  void _toggleSheet() {
    if (!_sheetController.isAttached) return;
    final target = _expandProgressNotifier.value > 0.35
        ? _peekFraction
        : _expandedFraction;
    _sheetController.animateTo(
      target,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final width = MediaQuery.sizeOf(context).width;
    final target = width < 400
        ? 0.90
        : width > 600
        ? (460 / width).clamp(0.45, 0.88)
        : 0.88;
    if (_pageController == null || (_fraction - target).abs() > 0.01) {
      final initial = widget.stations
          .indexWhere((s) => s.id == widget.selectedStationId)
          .clamp(0, (widget.stations.length - 1).clamp(0, 999));
      final page = _pageController?.hasClients == true
          ? (_pageController!.page?.round() ?? initial)
          : initial;
      _pageController?.dispose();
      _fraction = target;
      _pageController = PageController(
        initialPage: page,
        viewportFraction: target,
      );
    }
  }

  @override
  void didUpdateWidget(covariant StationCarouselSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedStationId != widget.selectedStationId) {
      final idx = widget.stations.indexWhere(
        (s) => s.id == widget.selectedStationId,
      );
      final ctrl = _pageController;
      if (idx >= 0 && ctrl != null && ctrl.hasClients) {
        if (ctrl.page?.round() != idx) {
          if (_expandProgressNotifier.value > 0.01) {
            ctrl.jumpToPage(idx);
          } else {
            ctrl.animateToPage(
              idx,
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
            );
          }
        }
      }
    }
  }

  @override
  void dispose() {
    _sheetController.removeListener(_syncSheetHeight);
    _sheetController.dispose();
    _expandProgressNotifier.dispose();
    _pageController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_lastStationCount != widget.stations.length) {
      _lastStationCount = widget.stations.length;
      _measuredExpandedHeight = null;
    }
    final scale = MediaQuery.textScalerOf(context).scale(1.0).clamp(1.0, 1.3);
    final peekCardHeight = 124.0 * scale;
    final peekSheetHeight = 20.0 + _measuredCardHeight + 8.0;
    final restCount = (widget.stations.length - 1).clamp(0, 50);
    final estimatedExpanded =
        20.0 + (188.0 * scale) + (restCount * ((86.0 * scale) + 10.0)) + 8.0;
    final contentExpandedHeight = _measuredExpandedHeight ?? estimatedExpanded;

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxHeight = constraints.maxHeight;
        _lastMaxHeight = maxHeight;
        final peekSize = (peekSheetHeight / maxHeight).clamp(0.12, 0.45);
        final expandedSize = (contentExpandedHeight / maxHeight).clamp(
          peekSize + 0.06,
          0.72,
        );
        _peekFraction = peekSize;
        _expandedFraction = expandedSize;

        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          final box =
              _selectedCardKey.currentContext?.findRenderObject() as RenderBox?;
          if (box != null && box.hasSize) {
            final h = box.size.height;
            if ((h - _measuredCardHeight).abs() > 1.0 &&
                _expandProgressNotifier.value <= 0.01) {
              setState(() => _measuredCardHeight = h);
              return;
            }
          }
          if (_expandProgressNotifier.value >= 0.98) {
            final expBox =
                _expandedContentKey.currentContext?.findRenderObject()
                    as RenderBox?;
            if (expBox != null && expBox.hasSize) {
              final targetH = 20.0 + expBox.size.height + 8.0;
              if (_measuredExpandedHeight == null ||
                  (targetH - _measuredExpandedHeight!).abs() > 2.0) {
                setState(() => _measuredExpandedHeight = targetH);
                return;
              }
            }
          }
          widget.peekHeightNotifier.value = peekSize * maxHeight;
          if (_sheetController.isAttached) {
            widget.sheetHeightNotifier.value =
                _sheetController.size * maxHeight;
          } else {
            widget.sheetHeightNotifier.value = peekSize * maxHeight;
          }
        });

        return DraggableScrollableSheet(
          controller: _sheetController,
          initialChildSize: peekSize,
          minChildSize: peekSize,
          maxChildSize: expandedSize,
          snap: true,
          snapSizes: [peekSize, expandedSize],
          builder: (context, scrollController) {
            final palette = SunvinePalette.of(context);
            return Container(
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x26000712),
                    blurRadius: 16,
                    offset: Offset(0, -4),
                  ),
                ],
              ),
              child: CustomScrollView(
                controller: scrollController,
                physics: const ClampingScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _toggleSheet,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 8, bottom: 8),
                        child: Center(
                          child: Container(
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                              color: SunvineColors.border,
                              borderRadius: BorderRadius.circular(99),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: ValueListenableBuilder<double>(
                      valueListenable: _expandProgressNotifier,
                      builder: (context, progress, _) => SheetMorphContent(
                        stations: widget.stations,
                        selectedStationId: widget.selectedStationId,
                        peekCardHeight: peekCardHeight,
                        selectedCardKey: _selectedCardKey,
                        expandedContentKey: _expandedContentKey,
                        viewportFraction: _fraction,
                        expandProgress: progress,
                        pageController: _pageController,
                        onPageChanged: widget.onPageChanged,
                        onSelectStation: widget.onSelectStation,
                        onOpenStation: widget.onOpenStation,
                        onNavigateStation: widget.onNavigateStation,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
