import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../charging/presentation/qr_scanner_screen.dart';

class MapRightFabs extends StatelessWidget {
  const MapRightFabs({required this.onListTap, super.key});

  final VoidCallback onListTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _MapActionButton(
          icon: Icons.format_list_bulleted_rounded,
          background: SunvineColors.canvas,
          foreground: SunvineColors.navy,
          onTap: onListTap,
        ),
        const SizedBox(height: 10),
        _MapActionButton(
          icon: Icons.qr_code_scanner_rounded,
          background: SunvineColors.primary,
          foreground: SunvineColors.navy,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const QrScannerScreen()),
          ),
        ),
      ],
    );
  }
}

class _MapActionButton extends StatelessWidget {
  const _MapActionButton({
    required this.icon,
    required this.background,
    required this.foreground,
    required this.onTap,
  });

  final IconData icon;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(14),
      elevation: 3,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          width: 46,
          height: 46,
          child: Icon(icon, color: foreground),
        ),
      ),
    );
  }
}
