import 'package:material_ui/material_ui.dart';

import '../../../shared/widgets/sunvine_widgets.dart';

class WalletHeader extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(18, topPad + 18, 18, 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0D1B3E), Color(0xFF282038)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        children: [
          const SunvineWordmark(color: Colors.white, fontSize: 24),
          const SizedBox(height: 6),
          const Text(
            'Sunvine Prepaid Wallet',
            style: TextStyle(color: Colors.white, fontSize: 15),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '₹ ${availableRupees.toStringAsFixed(2)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    heldRupees > 0
                        ? 'Available • Held: ₹${heldRupees.toStringAsFixed(2)}'
                        : 'Available Balance',
                    style: const TextStyle(
                      color: Color(0xFFCBD5E1),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              InkWell(
                onTap: topupBusy ? null : onAddCredits,
                borderRadius: BorderRadius.circular(10),
                child: Opacity(
                  opacity: topupBusy ? 0.6 : 1.0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      topupBusy ? 'Processing...' : '+ Add Credits',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
