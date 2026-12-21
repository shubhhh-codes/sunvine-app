import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../shared/widgets/sunvine_widgets.dart';

class AddCreditsSheet extends StatefulWidget {
  const AddCreditsSheet({required this.onAdded, super.key});

  final Future<bool> Function(double amountRupees) onAdded;

  @override
  State<AddCreditsSheet> createState() => _AddCreditsSheetState();
}

class _AddCreditsSheetState extends State<AddCreditsSheet> {
  final TextEditingController _amountController = TextEditingController(
    text: '500',
  );
  bool _submitting = false;
  String? _errorText;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    final val = double.tryParse(_amountController.text.trim()) ?? 0;
    if (val <= 0) {
      setState(() => _errorText = 'Enter a valid amount greater than ₹0.');
      return;
    }
    setState(() {
      _submitting = true;
      _errorText = null;
    });
    final shouldClose = await widget.onAdded(val);
    if (!mounted) return;
    if (shouldClose) {
      Navigator.of(context).pop();
    } else {
      setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = SunvinePalette.of(context);
    return PopScope(
      canPop: !_submitting,
      child: Container(
        padding: EdgeInsets.fromLTRB(
          20,
          16,
          20,
          MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(SunvineRadii.sheet),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Credits ₹',
                    style: TextStyle(
                      color: p.textPrimary,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '1 Credit = 1 INR',
                    style: TextStyle(color: p.textSecondary, fontSize: 13),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Adding to Sunvine wallet',
                style: TextStyle(color: p.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 18),
              TextField(
                controller: _amountController,
                enabled: !_submitting,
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
                    onPressed: _submitting
                        ? null
                        : () => setState(() => _amountController.text = amt),
                  );
                }).toList(),
              ),
              if (_errorText != null) ...[
                const SizedBox(height: 10),
                Text(
                  _errorText!,
                  style: const TextStyle(
                    color: Colors.redAccent,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: 18),
              PrimaryButton(
                label: _submitting ? 'Starting Payment...' : 'Proceed to Pay',
                onPressed: _submitting ? null : _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
