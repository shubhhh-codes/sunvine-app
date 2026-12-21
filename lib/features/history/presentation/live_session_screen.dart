import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/network/sunvine_api_client.dart';
import '../../charging/data/charging_repository.dart';

class LiveSessionScreen extends StatefulWidget {
  const LiveSessionScreen({required this.sessionId, super.key});

  final String sessionId;

  @override
  State<LiveSessionScreen> createState() => _LiveSessionScreenState();
}

class _LiveSessionScreenState extends State<LiveSessionScreen> {
  final ChargingRepository _repo = ChargingRepository();
  SessionReceiptModel? _receipt;
  Timer? _pollTimer;
  bool _loading = true;
  bool _stopping = false;
  bool _fetchingReceipt = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _fetchReceipt();
    _pollTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (_receipt == null || _receipt!.isActiveLike) {
        _fetchReceipt();
      } else {
        _pollTimer?.cancel();
      }
    });
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<void> _fetchReceipt() async {
    if (_fetchingReceipt) return;
    _fetchingReceipt = true;
    try {
      final data = await _repo.getSessionReceipt(widget.sessionId);
      if (!mounted) return;
      setState(() {
        _receipt = data;
        _loading = false;
        _errorText = null;
      });
      if (!data.isActiveLike) {
        _pollTimer?.cancel();
      }
    } on SunvineApiException catch (err) {
      if (!mounted) return;
      setState(() {
        _errorText = err.message;
        _loading = false;
      });
    } finally {
      _fetchingReceipt = false;
    }
  }

  Future<void> _stopCharging() async {
    if (_stopping) return;
    setState(() => _stopping = true);
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Stop Charging?'),
          content: const Text('Are you sure you want to stop this session?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Keep Charging'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Stop'),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
      await _repo.stopSession(widget.sessionId);
      await _fetchReceipt();
    } on SunvineApiException catch (err) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(err.message)));
    } finally {
      if (mounted) setState(() => _stopping = false);
    }
  }

  String _statusSubtitle(SessionReceiptModel r) {
    switch (r.status) {
      case 'INITIATING':
        return 'Waiting for charger confirmation...';
      case 'UNCERTAIN_START':
        return 'Verifying charger start...';
      case 'PROVISIONAL_REVIEW':
        return 'Provisional — Under Finance Review';
      case 'COMPLETED':
        return r.stopReason == 'INSUFFICIENT_FUNDS_AUTO_STOP'
            ? 'Auto-stopped: Wallet balance limit reached'
            : 'Session completed';
      default:
        return r.status;
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = _receipt;
    return Scaffold(
      appBar: AppBar(title: const Text('Charging Session')),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : r == null
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    _errorText ?? 'Unable to load session.',
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                ),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: SunvinePalette.of(context).vehicleChipBg,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            r.status,
                            style: TextStyle(
                              color: SunvinePalette.of(context).textPrimary,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _statusSubtitle(r),
                            style: TextStyle(
                              color:
                                  r.stopReason ==
                                          'INSUFFICIENT_FUNDS_AUTO_STOP' ||
                                      r.status == 'PROVISIONAL_REVIEW'
                                  ? Colors.deepOrange
                                  : SunvinePalette.of(context).textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            '${r.stationName} • ${r.ocppIdentity} (${r.connectorType}, ${r.maxKw}kW)',
                            style: TextStyle(
                              color: SunvinePalette.of(context).textSecondary,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _MetricRow(
                      label: 'Energy Consumed',
                      value: '${(r.consumedWh / 1000).toStringAsFixed(3)} kWh',
                    ),
                    _MetricRow(
                      label: 'Tariff Rate',
                      value:
                          '₹${(r.ratePaisePerKwh / 100).toStringAsFixed(2)}/kWh',
                    ),
                    _MetricRow(
                      label: 'Held Wallet Balance',
                      value: '₹${(r.heldPaise / 100).toStringAsFixed(2)}',
                    ),
                    const Divider(height: 28),
                    Text(
                      r.status == 'COMPLETED'
                          ? 'GST Tax Receipt'
                          : 'Running Estimate',
                      style: TextStyle(
                        color: SunvinePalette.of(context).textPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (r.receiptNumber != null)
                      _MetricRow(
                        label: 'Receipt No (SAC ${r.sacCode})',
                        value: r.receiptNumber!,
                      ),
                    _MetricRow(
                      label: 'Energy Charges',
                      value: '₹${(r.energyPaise / 100).toStringAsFixed(2)}',
                    ),
                    _MetricRow(
                      label: 'CGST (9%)',
                      value: '₹${(r.cgstPaise / 100).toStringAsFixed(2)}',
                    ),
                    _MetricRow(
                      label: 'SGST (9%)',
                      value: '₹${(r.sgstPaise / 100).toStringAsFixed(2)}',
                    ),
                    _MetricRow(
                      label: 'Total Amount',
                      value: '₹${(r.totalPaise / 100).toStringAsFixed(2)}',
                      bold: true,
                    ),
                    const SizedBox(height: 24),
                    if (r.status == 'ACTIVE')
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: SunvinePalette.of(context)
                                .chipSelectedBg,
                            foregroundColor: SunvinePalette.of(context)
                                .chipSelectedFg,
                          ),
                          onPressed: _stopping ? null : _stopCharging,
                          child: Text(
                            _stopping ? 'Stopping...' : 'Stop Charging',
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

class _MetricRow extends StatelessWidget {
  const _MetricRow({
    required this.label,
    required this.value,
    this.bold = false,
  });

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      color: SunvinePalette.of(context).textPrimary,
      fontSize: bold ? 16 : 14,
      fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(value, style: style),
        ],
      ),
    );
  }
}
