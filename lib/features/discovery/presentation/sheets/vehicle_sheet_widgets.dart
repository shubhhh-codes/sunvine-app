import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../support/data/profile_repository.dart';

class SavedVehicleTile extends StatelessWidget {
  const SavedVehicleTile({
    required this.vehicle,
    required this.busy,
    required this.onSelect,
    required this.onDelete,
    super.key,
  });

  final UserVehicleModel vehicle;
  final bool busy;
  final VoidCallback onSelect;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final p = SunvinePalette.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: vehicle.isDefault ? p.selectedCardBg : p.surfaceMuted,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: vehicle.isDefault
              ? SunvineColors.selectedGreenBorder
              : p.border,
        ),
      ),
      child: ListTile(
        onTap: busy ? null : onSelect,
        leading: Icon(
          vehicle.vehicleType == '2W'
              ? Icons.two_wheeler_rounded
              : Icons.directions_car_rounded,
          color: p.textPrimary,
        ),
        title: Text(
          vehicle.makeModel,
          style: TextStyle(color: p.textPrimary, fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          '${vehicle.categoryLabel} • ${vehicle.connectorType}${vehicle.isDefault ? ' • Default' : ''}',
          style: TextStyle(color: p.textSecondary, fontSize: 12),
        ),
        trailing: IconButton(
          onPressed: busy ? null : onDelete,
          icon: const Icon(Icons.delete_outline_rounded, size: 20),
        ),
      ),
    );
  }
}

class QuickVehicleCategoryPicker extends StatelessWidget {
  const QuickVehicleCategoryPicker({
    required this.selected,
    required this.onSelect,
    super.key,
  });

  final String selected;
  final ValueChanged<String> onSelect;

  static const _items = [
    ('2-Wheeler', Icons.two_wheeler_rounded),
    ('4-Wheeler', Icons.directions_car_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final p = SunvinePalette.of(context);
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: _items.map((item) {
        final active = selected == item.$1;
        return InkWell(
          onTap: () => onSelect(item.$1),
          borderRadius: BorderRadius.circular(14),
          child: Container(
            width: 124,
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: active ? p.selectedCardBg : p.surfaceMuted,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: active ? SunvineColors.selectedGreenBorder : p.border,
                width: 1.5,
              ),
            ),
            child: Column(
              children: [
                Icon(item.$2, size: 34, color: p.textPrimary),
                const SizedBox(height: 6),
                Text(
                  item.$1,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
