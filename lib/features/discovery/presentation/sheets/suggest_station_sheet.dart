import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/network/sunvine_api_client.dart';
import '../../../../shared/widgets/sunvine_widgets.dart';
import '../../data/stations_repository.dart';

class SuggestStationSheet extends StatefulWidget {
  const SuggestStationSheet({
    required this.latitude,
    required this.longitude,
    super.key,
  });

  final double latitude;
  final double longitude;

  @override
  State<SuggestStationSheet> createState() => _SuggestStationSheetState();
}

class _SuggestStationSheetState extends State<SuggestStationSheet> {
  final StationsRepository _repo = StationsRepository();
  final _nameCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  String _connector = 'CCS2';
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _addressCtrl.dispose();
    _cityCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_nameCtrl.text.trim().length < 3 ||
        _addressCtrl.text.trim().length < 5 ||
        _cityCtrl.text.trim().length < 2) {
      setState(() => _error = 'Enter station name, address, and city.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _repo.suggestStation(
        name: _nameCtrl.text,
        address: _addressCtrl.text,
        city: _cityCtrl.text,
        latitude: widget.latitude,
        longitude: widget.longitude,
        connectorTypes: _connector,
      );
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Thank you! Station submitted for verification.'),
        ),
      );
    } on SunvineApiException catch (err) {
      if (!mounted) return;
      setState(() => _error = err.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = SunvinePalette.of(context);
    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        14,
        20,
        16 + MediaQuery.of(context).viewInsets.bottom,
      ),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(SunvineRadii.sheet),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Suggest an EV Station',
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Using current map pin (${widget.latitude.toStringAsFixed(4)}, ${widget.longitude.toStringAsFixed(4)})',
                style: TextStyle(color: p.textSecondary, fontSize: 12),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Station / Host Name',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _addressCtrl,
                decoration: const InputDecoration(labelText: 'Full Address'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _cityCtrl,
                decoration: const InputDecoration(labelText: 'City'),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: ['CCS2', 'Type2', 'CCS2 + Type2'].map((c) {
                  return ChoiceChip(
                    label: Text(c),
                    selected: _connector == c,
                    onSelected: (_) => setState(() => _connector = c),
                  );
                }).toList(),
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(
                  _error!,
                  style: const TextStyle(color: SunvineColors.error),
                ),
              ],
              const SizedBox(height: 16),
              PrimaryButton(
                label: _busy ? 'Submitting...' : 'Submit Station',
                onPressed: _busy ? null : _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
