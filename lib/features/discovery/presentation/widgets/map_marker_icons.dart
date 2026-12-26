import 'dart:ui' as ui;

import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../data/prototype_stations.dart';
import '../../data/station_clustering.dart';

/// Caches generated marker [BitmapDescriptor]s per status, selection, zoom tier, and cluster count.
class MapMarkerIcons {
  MapMarkerIcons._(this._ratio);

  final double _ratio;
  final Map<String, BitmapDescriptor> _stationCache = {};
  final Map<int, BitmapDescriptor> _clusterCache = {};
  BitmapDescriptor? fallbackCluster;

  static Future<MapMarkerIcons> load({required double pixelRatio}) async {
    final cache = MapMarkerIcons._(pixelRatio.clamp(1.0, 4.0));
    for (final status in StationStatus.values) {
      await cache.preloadStation(status: status, selected: false);
      await cache.preloadStation(status: status, selected: true);
      await cache.preloadStation(
        status: status,
        selected: false,
        minimalDot: true,
      );
      await cache.preloadStation(
        status: status,
        selected: true,
        minimalDot: true,
      );
    }
    cache.fallbackCluster = await _buildClusterPin(
      count: 2,
      ratio: cache._ratio,
    );
    return cache;
  }

  Future<void> preloadStation({
    required StationStatus status,
    required bool selected,
    bool minimalDot = false,
  }) async {
    final key = '${status.name}_${selected}_$minimalDot';
    if (_stationCache.containsKey(key)) return;
    _stationCache[key] = minimalDot
        ? await _buildMinimalDot(
            status: status,
            selected: selected,
            ratio: _ratio,
          )
        : await _buildStatusPin(
            status: status,
            selected: selected,
            ratio: _ratio,
          );
  }

  BitmapDescriptor? forStation({
    required StationStatus status,
    required bool selected,
    bool minimalDot = false,
  }) {
    return _stationCache['${status.name}_${selected}_$minimalDot'];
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

  static Future<BitmapDescriptor> _buildMinimalDot({
    required StationStatus status,
    required bool selected,
    required double ratio,
  }) async {
    final size = (selected ? 18.0 : 14.0) * ratio;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final center = Offset(size / 2, size / 2);
    final dotRadius = (selected ? 6.4 : 4.8) * ratio;
    final fill = status == StationStatus.busy
        ? const Color(0xFFF97316)
        : SunvineColors.primary;

    canvas.drawCircle(
      center,
      dotRadius + 2.2 * ratio,
      Paint()..color = const Color(0x33000000),
    );
    canvas.drawCircle(
      center,
      dotRadius + 1.8 * ratio,
      Paint()..color = selected ? SunvineColors.navy : Colors.white,
    );
    canvas.drawCircle(center, dotRadius, Paint()..color = fill);
    if (!selected) {
      canvas.drawCircle(
        center,
        dotRadius,
        Paint()
          ..color = SunvineColors.navy.withValues(alpha: 0.45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0 * ratio,
      );
    }
    return _toDescriptor(recorder, size.round(), size.round(), ratio);
  }

  static Future<BitmapDescriptor> _buildClusterPin({
    required int count,
    required double ratio,
  }) async {
    final label = formatClusterCount(count);
    final tp = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          color: SunvineColors.navy,
          fontSize: 11.0 * ratio,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final badgeSize = 15.0 * ratio;
    final height = 22.0 * ratio;
    final padLeft = 3.5 * ratio;
    final gap = 4.5 * ratio;
    final padRight = 7.5 * ratio;
    final width = padLeft + badgeSize + gap + tp.width + padRight;

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, width, height),
      Radius.circular(height / 2),
    );

    canvas.drawRRect(rrect, Paint()..color = Colors.white);
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = const Color(0x220F172A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0 * ratio,
    );

    final badgeCenter = Offset(padLeft + badgeSize / 2, height / 2);
    canvas.drawCircle(
      badgeCenter,
      badgeSize / 2,
      Paint()..color = SunvineColors.primary.withValues(alpha: 0.28),
    );

    final br = badgeSize * 0.34;
    final bolt = Path()
      ..moveTo(badgeCenter.dx + br * 0.16, badgeCenter.dy - br * 0.72)
      ..lineTo(badgeCenter.dx - br * 0.40, badgeCenter.dy + br * 0.08)
      ..lineTo(badgeCenter.dx + br * 0.04, badgeCenter.dy + br * 0.08)
      ..lineTo(badgeCenter.dx - br * 0.16, badgeCenter.dy + br * 0.72)
      ..lineTo(badgeCenter.dx + br * 0.42, badgeCenter.dy - br * 0.08)
      ..lineTo(badgeCenter.dx - br * 0.02, badgeCenter.dy - br * 0.08)
      ..close();
    canvas.drawPath(bolt, Paint()..color = const Color(0xFF4D6600));

    tp.paint(
      canvas,
      Offset(padLeft + badgeSize + gap, (height - tp.height) / 2),
    );

    return _toDescriptor(recorder, width.ceil(), height.ceil(), ratio);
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
