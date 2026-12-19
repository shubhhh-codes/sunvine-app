import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../charging/presentation/qr_scanner_screen.dart';

class MapRightFabs extends StatelessWidget {
  const MapRightFabs({
    required this.onLocateTap,
    required this.onListTap,
    this.showListButton = true,
    super.key,
  });

  final VoidCallback onLocateTap;
  final VoidCallback onListTap;
  final bool showListButton;

  @override
  Widget build(BuildContext context) {
    final palette = SunvinePalette.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        MapActionButton(
          icon: Icons.my_location_rounded,
          background: palette.surface,
          foreground: palette.textPrimary,
          tooltip: 'My location',
          onTap: onLocateTap,
        ),
        if (showListButton) ...[
          const SizedBox(height: 12),
          MapActionButton(
            icon: Icons.format_list_bulleted_rounded,
            background: palette.surface,
            foreground: palette.textPrimary,
            tooltip: 'Station list',
            onTap: onListTap,
          ),
        ],
        const SizedBox(height: 12),
        FloatingActionButton.extended(
          heroTag: 'sunvine_scan_charge_fab',
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const QrScannerScreen()),
          ),
          backgroundColor: SunvineColors.primary,
          foregroundColor: SunvineColors.navy,
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          icon: const Icon(Icons.qr_code_scanner_rounded),
          label: const Text(
            'Scan & Charge',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
          ),
        ),
      ],
    );
  }
}

class MapActionButton extends StatelessWidget {
  const MapActionButton({
    required this.icon,
    required this.background,
    required this.foreground,
    required this.onTap,
    this.tooltip,
    super.key,
  });

  final IconData icon;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final button = Material(
      color: background,
      borderRadius: BorderRadius.circular(14),
      elevation: 3,
      shadowColor: const Color(0x220D1B3E),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          width: 48,
          height: 48,
          child: Icon(icon, color: foreground, size: 22),
        ),
      ),
    );
    return tooltip == null ? button : Tooltip(message: tooltip!, child: button);
  }
}

class FloatingTimeoutSnackbar extends StatelessWidget {
  const FloatingTimeoutSnackbar({required this.onRetry, super.key});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: Material(
        color: SunvineColors.navy,
        elevation: 6,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Row(
            children: [
              const Icon(
                Icons.location_off_rounded,
                color: SunvineColors.primary,
                size: 18,
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Location timed out',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              TextButton(
                onPressed: onRetry,
                style: TextButton.styleFrom(
                  foregroundColor: SunvineColors.primary,
                  minimumSize: const Size(48, 48),
                ),
                child: const Text(
                  'Retry',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
