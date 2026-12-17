import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_tokens.dart';
import '../../support/presentation/sparky_assistant_screen.dart';

class MapRightFabs extends StatelessWidget {
  const MapRightFabs({required this.onListTap, super.key});

  final VoidCallback onListTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _SquareFab(
          icon: Icons.qr_code_scanner_rounded,
          onTap: () => ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Prototype: QR Scanner opens here.')),
          ),
        ),
        const SizedBox(height: 10),
        _SquareFab(icon: Icons.format_list_bulleted_rounded, onTap: onListTap),
        const SizedBox(height: 10),
        InkWell(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const SparkyAssistantScreen(),
            ),
          ),
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: SunvineColors.navy,
              borderRadius: BorderRadius.circular(14),
              boxShadow: const [
                BoxShadow(color: Color(0x280D1B3E), blurRadius: 8),
              ],
            ),
            child: const Icon(Icons.smart_toy_rounded, color: Colors.white),
          ),
        ),
      ],
    );
  }
}

class _SquareFab extends StatelessWidget {
  const _SquareFab({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: SunvineColors.canvas,
      borderRadius: BorderRadius.circular(14),
      elevation: 3,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          width: 48,
          height: 48,
          child: Icon(icon, color: SunvineColors.navy),
        ),
      ),
    );
  }
}
