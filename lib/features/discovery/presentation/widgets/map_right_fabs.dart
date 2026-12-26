import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../charging/presentation/qr_scanner_screen.dart';

class MapFloatingActionRow extends StatelessWidget {
  const MapFloatingActionRow({
    required this.onLocateTap,
    required this.onListTap,
    super.key,
  });

  final VoidCallback onLocateTap;
  final VoidCallback onListTap;

  @override
  Widget build(BuildContext context) {
    final palette = SunvinePalette.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Material(
          color: SunvineColors.navy,
          borderRadius: BorderRadius.circular(999),
          elevation: 4,
          shadowColor: const Color(0x30000712),
          child: InkWell(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const QrScannerScreen()),
            ),
            borderRadius: BorderRadius.circular(999),
            child: const Padding(
              padding: EdgeInsets.fromLTRB(16, 11, 14, 11),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Charge now',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(
                    Icons.qr_code_scanner_rounded,
                    color: SunvineColors.primary,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _CircleMapAction(
              icon: Icons.my_location_rounded,
              background: palette.surface,
              foreground: palette.textPrimary,
              borderColor: palette.border,
              tooltip: 'My location',
              onTap: onLocateTap,
            ),
            const SizedBox(width: 8),
            _CircleMapAction(
              icon: Icons.format_list_bulleted_rounded,
              background: palette.surface,
              foreground: palette.textPrimary,
              borderColor: palette.border,
              tooltip: 'Station list',
              onTap: onListTap,
            ),
          ],
        ),
      ],
    );
  }
}

class _CircleMapAction extends StatelessWidget {
  const _CircleMapAction({
    required this.icon,
    required this.background,
    required this.foreground,
    required this.borderColor,
    required this.onTap,
    required this.tooltip,
  });

  final IconData icon;
  final Color background;
  final Color foreground;
  final Color borderColor;
  final VoidCallback onTap;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: background,
        shape: CircleBorder(side: BorderSide(color: borderColor)),
        elevation: 3,
        shadowColor: const Color(0x18000712),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 42,
            height: 42,
            child: Icon(icon, color: foreground, size: 20),
          ),
        ),
      ),
    );
  }
}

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
          backgroundColor: SunvineColors.navy,
          foregroundColor: Colors.white,
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          icon: const Icon(
            Icons.qr_code_scanner_rounded,
            color: SunvineColors.primary,
          ),
          label: const Text(
            'Charge now',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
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
      shadowColor: const Color(0x18000712),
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
