import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../shared/widgets/sunvine_widgets.dart';
import '../data/wallet_repository.dart';

class WalletLedgerList extends StatelessWidget {
  const WalletLedgerList({
    super.key,
    required this.loading,
    required this.transactions,
  });

  final bool loading;
  final List<WalletLedgerEntry> transactions;

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (transactions.isEmpty) {
      return const Center(
        child: EmptyStateView(
          icon: Icons.account_balance_wallet_outlined,
          title: 'No payment history found',
          subtitle:
              'Top up your wallet to view charging & credit transactions.',
        ),
      );
    }
    final p = SunvinePalette.of(context);
    return Column(
      children: transactions
          .map(
            (tx) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: p.surfaceMuted,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: p.border),
              ),
              child: Row(
                children: [
                  Icon(
                    tx.amountPaise >= 0
                        ? Icons.arrow_downward_rounded
                        : Icons.bolt_rounded,
                    color: tx.amountPaise >= 0
                        ? SunvineColors.success
                        : p.textPrimary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      tx.entryType,
                      style: TextStyle(
                        color: p.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    '${tx.amountPaise >= 0 ? '+' : ''}₹${(tx.amountPaise / 100).toStringAsFixed(2)}',
                    style: TextStyle(
                      color: tx.amountPaise >= 0
                          ? SunvineColors.success
                          : p.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}
