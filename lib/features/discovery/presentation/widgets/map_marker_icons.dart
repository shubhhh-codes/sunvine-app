import 'dart:ui' as ui;

import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_tokens.dart';

class MapMarkerIcons {
  MapMarkerIcons._({
    required this.sunvineDefault,
    required this.sunvineSelected,
    required this.partnerDefault,
    required this.partnerSelected,
  });

  final BitmapDescriptor sunvineDefault;
  final BitmapDescriptor sunvineSelected;
  final BitmapDescriptor partnerDefault;
  final BitmapDescriptor partnerSelected;

  BitmapDescriptor forStation({
    required bool isSunvineOwned,
    required bool selected,
  }) {
    if (isSunvineOwned) {
      return selected ? sunvineSelected : sunvineDefault;
    }
    return selected ? partnerSelected : partnerDefault;
  }

  static Future<MapMarkerIcons> load({required double pixelRatio}) async {
    final ratio = pixelRatio.clamp(1.0, 4.0);
    return MapMarkerIcons._(
      sunvineDefault: await _buildSunvinePin(selected: false, ratio: ratio),
      sunvineSelected: await _buildSunvinePin(selected: true, ratio: ratio),
      partnerDefault: await _buildPartnerPin(selected: false, ratio: ratio),
      partnerSelected: await _buildPartnerPin(selected: true, ratio: ratio),
    );
  }

  static Future<BitmapDescriptor> _buildSunvinePin({
    required bool selected,
    required double ratio,
  }) async {
    final w = (selected ? 28.0 : 23.0) * ratio;
    final h = (selected ? 36.0 : 30.0) * ratio;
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

    final pinPath = _teardropPath(w, h, headCenter, r);
    canvas.drawPath(pinPath, Paint()..color = SunvineColors.navy);
    canvas.drawPath(
      pinPath,
      Paint()
        ..color = SunvineColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = (selected ? 1.8 : 1.4) * ratio,
    );

    final bolt = Path()
      ..moveTo(headCenter.dx + r * 0.12, headCenter.dy - r * 0.50)
      ..lineTo(headCenter.dx - r * 0.30, headCenter.dy + r * 0.05)
      ..lineTo(headCenter.dx + r * 0.02, headCenter.dy + r * 0.05)
      ..lineTo(headCenter.dx - r * 0.12, headCenter.dy + r * 0.50)
      ..lineTo(headCenter.dx + r * 0.32, headCenter.dy - r * 0.05)
      ..lineTo(headCenter.dx - r * 0.02, headCenter.dy - r * 0.05)
      ..close();
    canvas.drawPath(bolt, Paint()..color = SunvineColors.primary);

    return _toDescriptor(recorder, w.round(), h.round(), ratio);
  }

  static Future<BitmapDescriptor> _buildPartnerPin({
    required bool selected,
    required double ratio,
  }) async {
    final w = (selected ? 22.0 : 18.0) * ratio;
    final h = (selected ? 28.0 : 23.0) * ratio;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final headCenter = Offset(w / 2, w * 0.48);
    final r = w * 0.38;

    final pinPath = _teardropPath(w, h, headCenter, r);
    canvas.drawPath(pinPath, Paint()..color = const Color(0xFF475569));
    canvas.drawPath(
      pinPath,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3 * ratio,
    );
    canvas.drawCircle(headCenter, r * 0.32, Paint()..color = Colors.white);

    return _toDescriptor(recorder, w.round(), h.round(), ratio);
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
