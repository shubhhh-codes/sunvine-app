import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_tokens.dart';

class StationDetailBottomBar extends StatelessWidget {
  const StationDetailBottomBar({
    required this.isSunvineOwned,
    required this.onStart,
    required this.onDirections,
    super.key,
  });

  final bool isSunvineOwned;
  final VoidCallback onStart;
  final VoidCallback onDirections;

  @override
  Widget build(BuildContext context) {
    final p = SunvinePalette.of(context);
    final bg = p.isDark ? SunvineColors.primary : SunvineColors.navy;
    final fg = p.isDark ? SunvineColors.navy : Colors.white;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: isSunvineOwned
            ? Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: onStart,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: bg,
                          foregroundColor: fg,
                          elevation: 0,
                          shape: const StadiumBorder(),
                        ),
                        icon: Icon(
                          Icons.bolt_rounded,
                          size: 19,
                          color: p.isDark
                              ? SunvineColors.navy
                              : SunvineColors.primary,
                        ),
                        label: const Text(
                          'Start Charging',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    height: 48,
                    child: OutlinedButton.icon(
                      onPressed: onDirections,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: p.textPrimary,
                        side: BorderSide(color: p.border, width: 1.3),
                        shape: const StadiumBorder(),
                      ),
                      icon: const Icon(Icons.directions_rounded, size: 18),
                      label: const Text(
                        'Directions',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              )
            : SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: onDirections,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: bg,
                    foregroundColor: fg,
                    elevation: 0,
                    shape: const StadiumBorder(),
                  ),
                  icon: const Icon(Icons.directions_rounded, size: 19),
                  label: const Text(
                    'Directions in Google Maps',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
      ),
    );
  }
}

class StationAmenitiesGrid extends StatelessWidget {
  const StationAmenitiesGrid({super.key});

  static const _items = [
    (Icons.local_parking_rounded, 'Parking'),
    (Icons.local_cafe_outlined, 'Cafe'),
    (Icons.wc_rounded, 'Restroom'),
    (Icons.wifi_rounded, 'Wi-Fi'),
  ];

  @override
  Widget build(BuildContext context) {
    final p = SunvinePalette.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Nearby Amenities',
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (var i = 0; i < _items.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: p.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: p.border),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(_items[i].$1, size: 20, color: p.textPrimary),
                        const SizedBox(height: 6),
                        Text(
                          _items[i].$2,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: p.textSecondary,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
