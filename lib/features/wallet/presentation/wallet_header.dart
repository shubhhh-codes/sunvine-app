import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_tokens.dart';

class WalletHeader extends StatefulWidget {
  const WalletHeader({
    required this.availableRupees,
    required this.heldRupees,
    required this.topupBusy,
    required this.onAddCredits,
    super.key,
  });

  final double availableRupees;
  final double heldRupees;
  final bool topupBusy;
  final VoidCallback? onAddCredits;

  @override
  State<WalletHeader> createState() => _WalletHeaderState();
}

class _WalletHeaderState extends State<WalletHeader> {
  static const _quickAmounts = <int>[200, 500, 1000, 2000];
  int _selectedAmount = 500;

  @override
  Widget build(BuildContext context) {
    final p = SunvinePalette.of(context);
    final ctaBg = p.isDark ? SunvineColors.primary : SunvineColors.navy;
    final ctaFg = p.isDark ? SunvineColors.navy : Colors.white;
    final ctaIconColor = p.isDark ? SunvineColors.navy : SunvineColors.primary;

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Wallet',
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: p.surfaceMuted,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: p.border),
                  ),
                  child: Text(
                    'Prepaid INR',
                    style: TextStyle(
                      color: p.textSecondary,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: BorderRadius.circular(SunvineRadii.card),
                border: Border.all(color: p.border),
                boxShadow: p.isDark
                    ? null
                    : const [
                        BoxShadow(
                          color: Color(0x0A000712),
                          blurRadius: 10,
                          offset: Offset(0, 3),
                        ),
                      ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Available Balance',
                              style: TextStyle(
                                color: p.textSecondary,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '₹${widget.availableRupees.toStringAsFixed(2)}',
                              style: TextStyle(
                                color: p.textPrimary,
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                height: 1.1,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: p.surfaceMuted,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'Held: ₹${widget.heldRupees.toStringAsFixed(2)}',
                          style: TextStyle(
                            color: p.textSecondary,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      for (var i = 0; i < _quickAmounts.length; i++) ...[
                        if (i > 0) const SizedBox(width: 8),
                        Expanded(
                          child: InkWell(
                            onTap: () => setState(
                              () => _selectedAmount = _quickAmounts[i],
                            ),
                            borderRadius: BorderRadius.circular(999),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color: _selectedAmount == _quickAmounts[i]
                                    ? p.selectedCardBg
                                    : p.surfaceMuted,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: _selectedAmount == _quickAmounts[i]
                                      ? SunvineColors.primary
                                      : p.border,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '₹${_quickAmounts[i]}',
                                style: TextStyle(
                                  color: p.textPrimary,
                                  fontSize: 12,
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
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton.icon(
                      onPressed: widget.topupBusy ? null : widget.onAddCredits,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ctaBg,
                        foregroundColor: ctaFg,
                        elevation: 0,
                        shape: const StadiumBorder(),
                      ),
                      icon: Icon(
                        Icons.add_circle_outline_rounded,
                        color: ctaIconColor,
                        size: 19,
                      ),
                      label: Text(
                        widget.topupBusy ? 'Processing...' : 'Add Money',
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
          ],
        ),
      ),
    );
  }
}
