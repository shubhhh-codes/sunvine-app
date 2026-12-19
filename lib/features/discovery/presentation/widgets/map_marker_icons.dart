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
    final w = (selected ? 34.0 : 24.0) * ratio;
    final h = (selected ? 44.0 : 32.0) * ratio;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final headCenter = Offset(w / 2, w * 0.48);
    final r = w * 0.40;

    if (selected) {
      canvas.drawCircle(
        headCenter,
        w * 0.48,
        Paint()..color = SunvineColors.primary.withValues(alpha: 0.35),
      );
    }

    final fillColor = selected ? SunvineColors.primary : colorForStatus(status);
    final borderColor = selected ? SunvineColors.navy : Colors.white;
    final iconColor = selected ? SunvineColors.navy : Colors.white;

    final pinPath = _teardropPath(w, h, headCenter, r);
    canvas.drawPath(pinPath, Paint()..color = fillColor);
    canvas.drawPath(
      pinPath,
      Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = (selected ? 2.2 : 1.5) * ratio,
    );

    final bolt = Path()
      ..moveTo(headCenter.dx + r * 0.12, headCenter.dy - r * 0.50)
      ..lineTo(headCenter.dx - r * 0.30, headCenter.dy + r * 0.05)
      ..lineTo(headCenter.dx + r * 0.02, headCenter.dy + r * 0.05)
      ..lineTo(headCenter.dx - r * 0.12, headCenter.dy + r * 0.50)
      ..lineTo(headCenter.dx + r * 0.32, headCenter.dy - r * 0.05)
      ..lineTo(headCenter.dx - r * 0.02, headCenter.dy - r * 0.05)
      ..close();
    canvas.drawPath(bolt, Paint()..color = iconColor);

    return _toDescriptor(recorder, w.round(), h.round(), ratio);
  }

  static Future<BitmapDescriptor> _buildClusterPin({
    required int count,
    required double ratio,
  }) async {
    final size = 38.0 * ratio;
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
        ..strokeWidth = 2.4 * ratio,
    );

    final tp = TextPainter(
      text: TextSpan(
        text: '$count',
        style: TextStyle(
          color: SunvineColors.primary,
          fontSize: 14 * ratio,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));

    return _toDescriptor(recorder, size.round(), size.round(), ratio);
  }

  static Path _teardropPath(double w, double h, Offset c, double r) {
    return Path()
      ..moveTo(w / 2, h * 0.94)
      ..quadraticBezierTo(c.dx - r * 1.05, c.dy + r * 0.72, c.dx - r, c.dy)
      ..arcToPoint(
        Offset(c.dx + r, c.dy),
        radius: Radius.circular(r),
        clockwise: true,
      )
      ..quadraticBezierTo(c.dx + r * 1.05, c.dy + r * 0.72, w / 2, h * 0.94)
      ..close();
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
