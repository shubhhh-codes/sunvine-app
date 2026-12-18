import 'dart:ui' as ui;

import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_tokens.dart';

Future<BitmapDescriptor> buildNavigationPuckIcon({
  required double pixelRatio,
}) async {
  const logicalSize = 28.0;
  final sizePx = (logicalSize * pixelRatio).roundToDouble();
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final center = Offset(sizePx / 2, sizePx / 2);

  canvas.drawCircle(
    center,
    sizePx * 0.44,
    Paint()..color = const Color(0x33000712),
  );
  canvas.drawCircle(center, sizePx * 0.34, Paint()..color = Colors.white);
  canvas.drawCircle(center, sizePx * 0.27, Paint()..color = SunvineColors.navy);

  final arrow = Path()
    ..moveTo(center.dx, center.dy - sizePx * 0.16)
    ..lineTo(center.dx + sizePx * 0.12, center.dy + sizePx * 0.10)
    ..lineTo(center.dx, center.dy + sizePx * 0.03)
    ..lineTo(center.dx - sizePx * 0.12, center.dy + sizePx * 0.10)
    ..close();
  canvas.drawPath(arrow, Paint()..color = SunvineColors.primary);

  final image = await recorder.endRecording().toImage(
    sizePx.toInt(),
    sizePx.toInt(),
  );
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  return BitmapDescriptor.bytes(
    bytes!.buffer.asUint8List(),
    imagePixelRatio: pixelRatio,
  );
}
