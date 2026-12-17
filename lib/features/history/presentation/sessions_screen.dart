import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_tokens.dart';

class SessionsScreen extends StatelessWidget {
  const SessionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Charging Sessions')),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: SunvineColors.warmCream,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(
                    Icons.ev_station_rounded,
                    color: SunvineColors.navy,
                    size: 36,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'No charging sessions yet',
                  style: TextStyle(
                    color: SunvineColors.navy,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Your active charges, completed kWh logs, and billing receipts will appear here.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: SunvineColors.textSecondary,
                    fontSize: 14,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
