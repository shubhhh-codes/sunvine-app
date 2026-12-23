import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_tokens.dart';

class StationBrandBadge extends StatelessWidget {
  const StationBrandBadge({
    required this.stationName,
    required this.isSunvineOwned,
    this.logoUrl,
    this.size = 42,
    this.circular = false,
    super.key,
  });

  final String stationName;
  final bool isSunvineOwned;
  final String? logoUrl;
  final double size;
  final bool circular;

  @override
  Widget build(BuildContext context) {
    final p = SunvinePalette.of(context);
    if (isSunvineOwned) {
      return Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          color: SunvineColors.navy,
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.bolt_rounded,
          color: SunvineColors.primary,
          size: size * 0.54,
        ),
      );
    }

    final remoteUrl = logoUrl?.trim();
    if (remoteUrl == null ||
        (!remoteUrl.startsWith('https://') &&
            !remoteUrl.startsWith('http://'))) {
      return _buildFallbackPump(p);
    }

    final useWhiteBg = circular || p.isDark;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: useWhiteBg ? Colors.white : Colors.transparent,
        shape: circular ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: circular ? null : BorderRadius.circular(10),
      ),
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.center,
      child: Image.network(
        remoteUrl,
        width: size,
        height: size,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
        errorBuilder: (_, _, _) => _buildFallbackPump(p),
      ),
    );
  }

  Widget _buildFallbackPump(SunvinePalette p) {
    return Container(
      width: size,
      height: size,
      decoration: circular
          ? BoxDecoration(color: p.surface, shape: BoxShape.circle)
          : null,
      alignment: Alignment.center,
      child: Icon(
        Icons.local_gas_station_rounded,
        color: p.isDark ? Colors.white : SunvineColors.navy,
        size: size * 0.62,
      ),
    );
  }
}
