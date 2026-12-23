import 'dart:ui' as ui;

import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../data/prototype_stations.dart';

/// Caches generated marker [BitmapDescriptor]s per status, selection, and cluster count.
class MapMarkerIcons {
  MapMarkerIcons._(this._ratio);

  final double _ratio;
  final Map<String, BitmapDescriptor> _stationCache = {};
  final Map<int, BitmapDescriptor> _clusterCache = {};

  static Future<MapMarkerIcons> load({required double pixelRatio}) async {
    final cache = MapMarkerIcons._(pixelRatio.clamp(1.0, 4.0));
    for (final status in StationStatus.values) {
      await cache.preloadStation(status: status, selected: false);
      await cache.preloadStation(status: status, selected: true);
    }
    return cache;
  }

  Future<void> preloadStation({
    required StationStatus status,
    required bool selected,
  }) async {
    final key = '${status.name}_$selected';
    if (_stationCache.containsKey(key)) return;
    _stationCache[key] = await _buildStatusPin(
      status: status,
      selected: selected,
      ratio: _ratio,
    );
  }

  BitmapDescriptor? forStation({
    required StationStatus status,
    required bool selected,
  }) {
    return _stationCache['${status.name}_$selected'];
  }

  BitmapDescriptor? clusterFor(int count) => _clusterCache[count];

  Future<BitmapDescriptor> getOrBuildCluster(int count) async {
    final existing = _clusterCache[count];
    if (existing != null) return existing;
    final built = await _buildClusterPin(count: count, ratio: _ratio);
    _clusterCache[count] = built;
    return built;
  }

  static Color colorForStatus(StationStatus status) {
    return switch (status) {
      StationStatus.available => SunvineColors.success,
      StationStatus.busy => const Color(0xFFF97316),
      StationStatus.offline => const Color(0xFF64748B),
    };
  }

  static Future<BitmapDescriptor> _buildStatusPin({
    required StationStatus status,
    required bool selected,
    required double ratio,
  }) async {
    // Minimal compact circular pin (24dp unselected, 30dp selected).
    final size = (selected ? 30.0 : 24.0) * ratio;
    final h = size + 5.0 * ratio;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final center = Offset(size / 2, size / 2);
    final r = size * 0.44;
    final ringColor = selected
        ? SunvineColors.primary
        : (status == StationStatus.offline
              ? const Color(0xFF64748B)
              : const Color(0xFF2898F3));

    final pointer = Path()
      ..moveTo(center.dx - 4.0 * ratio, size * 0.84)
      ..lineTo(center.dx, h - 1.2 * ratio)
      ..lineTo(center.dx + 4.0 * ratio, size * 0.84)
      ..close();
    canvas.drawPath(pointer, Paint()..color = ringColor);

    canvas.drawCircle(
      center,
      r + 1.5 * ratio,
      Paint()..color = const Color(0x22000000),
    );
    canvas.drawCircle(center, r, Paint()..color = ringColor);
    canvas.drawCircle(center, r * 0.78, Paint()..color = Colors.white);

    final boltColor = selected ? SunvineColors.navy : ringColor;
    final br = r * 0.50;
    final bolt = Path()
      ..moveTo(center.dx + br * 0.14, center.dy - br * 0.65)
      ..lineTo(center.dx - br * 0.36, center.dy + br * 0.06)
      ..lineTo(center.dx + br * 0.04, center.dy + br * 0.06)
      ..lineTo(center.dx - br * 0.14, center.dy + br * 0.65)
      ..lineTo(center.dx + br * 0.38, center.dy - br * 0.06)
      ..lineTo(center.dx - br * 0.02, center.dy - br * 0.06)
      ..close();
    canvas.drawPath(bolt, Paint()..color = boltColor);

    return _toDescriptor(recorder, size.round(), h.round(), ratio);
  }

  static Future<BitmapDescriptor> _buildClusterPin({
    required int count,
    required double ratio,
  }) async {
    final size = 30.0 * ratio;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final center = Offset(size / 2, size / 2);

    canvas.drawCircle(center, size * 0.48, Paint()..color = SunvineColors.navy);
    canvas.drawCircle(
      center,
      size * 0.44,
      Paint()
        ..color = SunvineColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0 * ratio,
    );

    final tp = TextPainter(
      text: TextSpan(
        text: '$count',
        style: TextStyle(
          color: SunvineColors.primary,
          fontSize: 12 * ratio,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));

    return _toDescriptor(recorder, size.round(), size.round(), ratio);
  }

  static Future<BitmapDescriptor> _toDescriptor(
    ui.PictureRecorder recorder,
    int width,
    int height,
    double ratio,
  ) async {
    final image = await recorder.endRecording().toImage(width, height);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return BitmapDescriptor.bytes(
      data!.buffer.asUint8List(),
      imagePixelRatio: ratio,
    );
  }
}
