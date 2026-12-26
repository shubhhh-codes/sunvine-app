import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/network/sunvine_api_client.dart';
import '../../charging/data/charging_repository.dart';
import 'live_session_screen.dart';

class SessionsScreen extends StatefulWidget {
  const SessionsScreen({super.key});

  @override
  State<SessionsScreen> createState() => _SessionsScreenState();
}

class _SessionsScreenState extends State<SessionsScreen> {
  final ChargingRepository _repo = ChargingRepository();
  List<ChargingSessionModel> _sessions = const [];
  Future<void>? _inFlightLoad;
  final Set<String> _stoppingIds = <String>{};
  String _filter = 'All';
  bool _loading = true;
  String? _errorText;

  List<ChargingSessionModel> get _filteredSessions {
    if (_filter == 'All') return _sessions;
    if (_filter == 'Active') {
      return _sessions.where((s) => s.isActiveLike).toList();
    }
    return _sessions.where((s) => !s.isActiveLike).toList();
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() {
    final existing = _inFlightLoad;
    if (existing != null) return existing;
    final future = _doLoad().whenComplete(() {
      _inFlightLoad = null;
    });
    _inFlightLoad = future;
    return future;
  }

  Future<void> _doLoad() async {
    if (mounted) {
      setState(() {
        _loading = true;
        _errorText = null;
      });
    }
    try {
      final list = await _repo.getSessions();
      if (!mounted) return;
      setState(() => _sessions = list);
    } on SunvineApiException catch (err) {
      if (!mounted) return;
      setState(() => _errorText = err.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _stop(String sessionId) async {
    if (_stoppingIds.contains(sessionId)) return;
    setState(() => _stoppingIds.add(sessionId));
    try {
      await _repo.stopSession(sessionId);
      await _load();
    } on SunvineApiException catch (err) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(err.message)));
    } finally {
      if (mounted) {
        setState(() => _stoppingIds.remove(sessionId));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = SunvinePalette.of(context);
    final items = _filteredSessions;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sessions'),
        actions: [
          IconButton(onPressed: _load, icon: const Icon(Icons.refresh_rounded)),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Row(
                children: [
                  for (final label in ['All', 'Completed', 'Active']) ...[
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: InkWell(
                        onTap: () => setState(() => _filter = label),
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: _filter == label
                                ? p.chipSelectedBg
                                : p.surface,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: _filter == label
                                  ? p.chipSelectedBg
                                  : p.border,
                            ),
                          ),
                          child: Text(
                            label,
                            style: TextStyle(
                              color: _filter == label
                                  ? p.chipSelectedFg
                                  : p.textSecondary,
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
            ),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _errorText != null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          _errorText!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.redAccent),
                        ),
                      ),
                    )
                  : items.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'No charging sessions found. Scan a charger QR to start.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: SunvineColors.textSecondary,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _load,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final s = items[index];
                          final startWh = s.startWh ?? 0;
                          final endWh = s.stopWh ?? s.lastWh ?? startWh;
                          final kwh = ((endWh - startWh) / 1000).clamp(0, 9999);
                          return InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () => Navigator.of(context)
                                .push(
                                  MaterialPageRoute<void>(
                                    builder: (_) =>
                                        LiveSessionScreen(sessionId: s.id),
                                  ),
                                )
                                .then((_) => _load()),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: s.isActiveLike
                                    ? p.selectedCardBg
                                    : p.surface,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: s.isActiveLike
                                      ? SunvineColors.primary
                                      : p.border,
                                  width: s.isActiveLike ? 1.5 : 1,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 9,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: s.isActiveLike
                                              ? SunvineColors.selectedGreenBg
                                              : p.surfaceMuted,
                                          borderRadius: BorderRadius.circular(
                                            999,
                                          ),
                                        ),
                                        child: Text(
                                          s.status,
                                          style: TextStyle(
                                            color: s.isActiveLike
                                                ? SunvineColors.navy
                                                : p.textSecondary,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                      const Spacer(),
                                      if (s.finalTotalPaise != null)
                                        Text(
                                          '₹${(s.finalTotalPaise! / 100).toStringAsFixed(2)}',
                                          style: TextStyle(
                                            color: p.textPrimary,
                                            fontSize: 15,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    s.status == 'PROVISIONAL_REVIEW'
                                        ? 'Provisional — Under Finance review${s.stopReason != null ? ' • ${s.stopReason}' : ''}'
                                        : 'Energy: ${kwh.toStringAsFixed(2)} kWh${s.stopReason != null ? ' • ${s.stopReason}' : ''}',
                                    style: TextStyle(
                                      color: p.textSecondary,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  if (s.status == 'ACTIVE') ...[
                                    const SizedBox(height: 10),
                                    SizedBox(
                                      width: double.infinity,
                                      height: 44,
                                      child: ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: p.chipSelectedBg,
                                          foregroundColor: p.chipSelectedFg,
                                          elevation: 0,
                                          shape: const StadiumBorder(),
                                        ),
                                        onPressed: _stoppingIds.contains(s.id)
                                            ? null
                                            : () => _stop(s.id),
                                        child: Text(
                                          _stoppingIds.contains(s.id)
                                              ? 'Stopping...'
                                              : 'Stop Charging',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
