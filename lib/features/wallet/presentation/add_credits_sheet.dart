import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_tokens.dart';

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

  static const _quickAmounts = <int>[200, 500, 1000, 2000];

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
    final selected = int.tryParse(_amountController.text.trim());
    final ctaBg = p.isDark ? SunvineColors.primary : SunvineColors.navy;
    final ctaFg = p.isDark ? SunvineColors.navy : Colors.white;
    final ctaIcon = p.isDark ? SunvineColors.navy : SunvineColors.primary;

    return PopScope(
      canPop: !_submitting,
      child: Container(
        padding: EdgeInsets.fromLTRB(
          20,
          12,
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
            children: [
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: p.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Add Money to Wallet',
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _submitting
                        ? null
                        : () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close_rounded, color: p.textPrimary),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: p.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: SunvineColors.primary, width: 2),
                ),
                child: TextField(
                  controller: _amountController,
                  enabled: !_submitting,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  onChanged: (_) => setState(() => _errorText = null),
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                  ),
                  decoration: InputDecoration(
                    prefixText: '₹ ',
                    prefixStyle: TextStyle(
                      color: p.textPrimary,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                  ),
                ),
              ),
              if (_errorText != null) ...[
                const SizedBox(height: 8),
                Text(
                  _errorText!,
                  style: const TextStyle(color: Colors.redAccent, fontSize: 12),
                ),
              ],
              const SizedBox(height: 14),
              Row(
                children: [
                  for (var i = 0; i < _quickAmounts.length; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(
                      child: InkWell(
                        onTap: _submitting
                            ? null
                            : () => setState(() {
                                _amountController.text = '${_quickAmounts[i]}';
                                _errorText = null;
                              }),
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          decoration: BoxDecoration(
                            color: selected == _quickAmounts[i]
                                ? p.chipSelectedBg
                                : p.surface,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: selected == _quickAmounts[i]
                                  ? p.chipSelectedBg
                                  : p.border,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '₹${_quickAmounts[i]}',
                            style: TextStyle(
                              color: selected == _quickAmounts[i]
                                  ? p.chipSelectedFg
                                  : p.textPrimary,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 14),
              Text(
                'Instant UPI, Card & NetBanking via Razorpay. Unused balance never expires.',
                textAlign: TextAlign.center,
                style: TextStyle(color: p.textSecondary, fontSize: 12),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: _submitting ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ctaBg,
                    foregroundColor: ctaFg,
                    elevation: 0,
                    shape: const StadiumBorder(),
                  ),
                  icon: Icon(Icons.bolt_rounded, color: ctaIcon, size: 19),
                  label: Text(
                    _submitting
                        ? 'Starting Checkout...'
                        : 'Proceed to Pay ₹${_amountController.text.trim().isEmpty ? '0' : _amountController.text.trim()}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
