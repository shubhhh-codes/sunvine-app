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
  bool _loading = true;
  String? _errorText;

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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Charging Sessions'),
        actions: [
          IconButton(onPressed: _load, icon: const Icon(Icons.refresh_rounded)),
        ],
      ),
      body: SafeArea(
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
            : _sessions.isEmpty
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'No charging sessions yet. Scan a Sunvine charger QR to start.',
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
                  itemCount: _sessions.length,
                  itemBuilder: (context, index) {
                    final s = _sessions[index];
                    final startWh = s.startWh ?? 0;
                    final endWh = s.stopWh ?? s.lastWh ?? startWh;
                    final kwh = ((endWh - startWh) / 1000).clamp(0, 9999);
                    return InkWell(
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
                              ? SunvinePalette.of(context).vehicleChipBg
                              : SunvinePalette.of(context).surfaceMuted,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: SunvinePalette.of(context).border,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  s.status,
                                  style: TextStyle(
                                    color: SunvinePalette.of(context)
                                        .textPrimary,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const Spacer(),
                                if (s.finalTotalPaise != null)
                                  Text(
                                    '₹${(s.finalTotalPaise! / 100).toStringAsFixed(2)}',
                                    style: TextStyle(
                                      color: SunvinePalette.of(context)
                                          .textPrimary,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Energy: ${kwh.toStringAsFixed(2)} kWh${s.stopReason != null ? ' • ${s.stopReason}' : ''}',
                              style: TextStyle(
                                color: SunvinePalette.of(context).textSecondary,
                                fontSize: 13,
                              ),
                            ),
                            if (s.status == 'ACTIVE') ...[
                              const SizedBox(height: 10),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: SunvinePalette.of(context)
                                        .chipSelectedBg,
                                    foregroundColor: SunvinePalette.of(context)
                                        .chipSelectedFg,
                                  ),
                                  onPressed: _stoppingIds.contains(s.id)
                                      ? null
                                      : () => _stop(s.id),
                                  child: Text(
                                    _stoppingIds.contains(s.id)
                                        ? 'Stopping...'
                                        : 'Stop Charging',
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
    );
  }
}
