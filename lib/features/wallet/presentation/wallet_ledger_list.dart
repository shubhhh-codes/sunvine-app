import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../shared/widgets/sunvine_widgets.dart';
import '../data/wallet_repository.dart';

class WalletLedgerList extends StatefulWidget {
  const WalletLedgerList({
    super.key,
    required this.loading,
    required this.transactions,
  });

  final bool loading;
  final List<WalletLedgerEntry> transactions;

  @override
  State<WalletLedgerList> createState() => _WalletLedgerListState();
}

class _WalletLedgerListState extends State<WalletLedgerList> {
  static const _filters = ['All', 'Top-ups', 'Charging', 'Refunds'];
  String _selectedFilter = 'All';

  List<WalletLedgerEntry> _filtered() {
    if (_selectedFilter == 'All') return widget.transactions;
    return widget.transactions.where((tx) {
      final type = tx.entryType.toUpperCase();
      return switch (_selectedFilter) {
        'Top-ups' => type.contains('TOPUP') || type.contains('CREDIT'),
        'Charging' => type.contains('METER') || type.contains('HOLD'),
        'Refunds' => type.contains('REFUND') || type.contains('RELEASE'),
        _ => true,
      };
    }).toList();
  }

  String _readableTitle(String entryType) {
    final upper = entryType.toUpperCase();
    if (upper.contains('TOPUP')) return 'Wallet Top-up';
    if (upper.contains('METER_DEBIT')) return 'Charging Meter Debit';
    if (upper.contains('HOLD_RELEASE') || upper.contains('RELEASE')) {
      return 'Session Hold Release';
    }
    if (upper.contains('HOLD')) return 'Charging Session Hold';
    if (upper.contains('REFUND')) return 'Wallet Refund';
    return entryType;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    final p = SunvinePalette.of(context);
    final items = _filtered();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (var i = 0; i < _filters.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                InkWell(
                  onTap: () => setState(() => _selectedFilter = _filters[i]),
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: _selectedFilter == _filters[i]
                          ? p.chipSelectedBg
                          : p.surface,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: _selectedFilter == _filters[i]
                            ? p.chipSelectedBg
                            : p.border,
                      ),
                    ),
                    child: Text(
                      _filters[i],
                      style: TextStyle(
                        color: _selectedFilter == _filters[i]
                            ? p.chipSelectedFg
                            : p.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (items.isEmpty)
          const Center(
            child: EmptyStateView(
              icon: Icons.account_balance_wallet_outlined,
              title: 'No payment history found',
              subtitle:
                  'Top up your wallet to view charging & credit transactions.',
            ),
          )
        else
          for (final tx in items)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: p.border),
              ),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: p.surfaceMuted,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      tx.amountPaise >= 0
                          ? Icons.arrow_downward_rounded
                          : Icons.bolt_rounded,
                      size: 19,
                      color: tx.amountPaise >= 0
                          ? SunvineColors.success
                          : p.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _readableTitle(tx.entryType),
                          style: TextStyle(
                            color: p.textPrimary,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          tx.entryType,
                          style: TextStyle(
                            color: p.textSecondary,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${tx.amountPaise >= 0 ? '+' : ''}₹${(tx.amountPaise / 100).toStringAsFixed(2)}',
                    style: TextStyle(
                      color: tx.amountPaise >= 0
                          ? SunvineColors.success
                          : p.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
      ],
    );
  }
}
