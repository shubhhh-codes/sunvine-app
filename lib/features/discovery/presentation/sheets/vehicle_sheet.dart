import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../shared/widgets/sunvine_widgets.dart';

class VehicleSheet extends StatefulWidget {
  const VehicleSheet({
    required this.initialVehicle,
    required this.onApply,
    super.key,
  });

  final String initialVehicle;
  final ValueChanged<String> onApply;

  @override
  State<VehicleSheet> createState() => _VehicleSheetState();
}

class _VehicleSheetState extends State<VehicleSheet> {
  late String _selected = widget.initialVehicle;

  static const _vehicles = [
    ('2-Wheeler', Icons.two_wheeler_rounded),
    ('4-Wheeler', Icons.directions_car_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      decoration: const BoxDecoration(
        color: SunvineColors.canvas,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(SunvineRadii.sheet),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: SunvineColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'My Vehicles',
              style: TextStyle(
                color: SunvineColors.navy,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: _vehicles.map((item) {
                final active = _selected == item.$1;
                return Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: InkWell(
                    onTap: () => setState(() => _selected = item.$1),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      width: 124,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      decoration: BoxDecoration(
                        color: active
                            ? SunvineColors.selectedGreenBg
                            : SunvineColors.subtle,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: active
                              ? SunvineColors.selectedGreenBorder
                              : SunvineColors.border,
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(item.$2, size: 42, color: SunvineColors.navy),
                          const SizedBox(height: 10),
                          Text(
                            item.$1,
                            style: const TextStyle(
                              color: SunvineColors.navy,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text(
                      'Add New',
                      style: TextStyle(
                        color: SunvineColors.primary,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: PrimaryButton(
                    label: 'Apply',
                    onPressed: () {
                      widget.onApply(_selected);
                      Navigator.of(context).pop();
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
