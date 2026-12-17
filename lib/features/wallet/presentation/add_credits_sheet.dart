import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../shared/widgets/sunvine_widgets.dart';

class AddCreditsSheet extends StatefulWidget {
  const AddCreditsSheet({required this.onAdded, super.key});

  final ValueChanged<double> onAdded;

  @override
  State<AddCreditsSheet> createState() => _AddCreditsSheetState();
}

class _AddCreditsSheetState extends State<AddCreditsSheet> {
  final TextEditingController _amountController = TextEditingController(
    text: '500',
  );

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        MediaQuery.of(context).viewInsets.bottom + 16,
      ),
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
            const Row(
              children: [
                Text(
                  'Credits ₹',
                  style: TextStyle(
                    color: SunvineColors.navy,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Spacer(),
                Text(
                  '1 Credit = 1 INR',
                  style: TextStyle(
                    color: SunvineColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              'Adding to Sunvine wallet',
              style: TextStyle(
                color: SunvineColors.textSecondary,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 18),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: 'Enter Amount',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: ['500', '1000', '1500'].map((amt) {
                return ActionChip(
                  label: Text('+$amt'),
                  onPressed: () => setState(() => _amountController.text = amt),
                );
              }).toList(),
            ),
            const SizedBox(height: 18),
            PrimaryButton(
              label: 'Proceed to Pay (Prototype)',
              onPressed: () {
                final val = double.tryParse(_amountController.text.trim()) ?? 0;
                if (val > 0) widget.onAdded(val);
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}
