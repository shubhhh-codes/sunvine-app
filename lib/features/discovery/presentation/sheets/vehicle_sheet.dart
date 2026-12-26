import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/network/sunvine_api_client.dart';
import '../../../../shared/widgets/sunvine_widgets.dart';
import '../../../support/data/profile_repository.dart';
import 'vehicle_sheet_widgets.dart';

class VehicleSheet extends StatefulWidget {
  const VehicleSheet({
    required this.initialVehicle,
    required this.onApply,
    super.key,
  });

  final String initialVehicle;
  final ValueChanged<String> onApply;

  @override
  State<VehicleSheet> createState() => _VehicleSheetState();
}

class _VehicleSheetState extends State<VehicleSheet> {
  final ProfileRepository _repo = ProfileRepository();
  late String _selectedCategory = widget.initialVehicle;
  List<UserVehicleModel> _savedVehicles = const [];
  bool _loading = true;
  bool _adding = false;
  bool _busy = false;
  String? _error;

  String _newType = '4W';
  String _newConnector = 'CCS2';
  final TextEditingController _modelController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadVehicles();
  }

  @override
  void dispose() {
    _modelController.dispose();
    super.dispose();
  }

  Future<void> _loadVehicles() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final profile = await _repo.getProfile();
      if (!mounted) return;
      setState(() {
        _savedVehicles = profile.vehicles;
        final def = profile.vehicles.where((v) => v.isDefault).firstOrNull;
        if (def != null) _selectedCategory = def.categoryLabel;
      });
    } on SunvineApiException catch (err) {
      if (!mounted) return;
      setState(() => _error = err.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _saveNewVehicle() async {
    final model = _modelController.text.trim();
    if (model.length < 2) {
      setState(() => _error = 'Enter your vehicle make & model');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final created = await _repo.addVehicle(
        vehicleType: _newType,
        makeModel: model,
        connectorType: _newConnector,
        isDefault: _savedVehicles.isEmpty,
      );
      if (!mounted) return;
      _modelController.clear();
      setState(() {
        _adding = false;
        _selectedCategory = created.categoryLabel;
      });
      await _loadVehicles();
    } on SunvineApiException catch (err) {
      if (!mounted) return;
      setState(() => _error = err.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _selectVehicle(UserVehicleModel v) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _repo.setDefaultVehicle(v.id);
      if (!mounted) return;
      setState(() => _selectedCategory = v.categoryLabel);
      await _loadVehicles();
    } on SunvineApiException catch (err) {
      if (!mounted) return;
      setState(() => _error = err.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _deleteVehicle(UserVehicleModel v) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _repo.deleteVehicle(v.id);
      await _loadVehicles();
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
        12,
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
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: p.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'My EV Vehicles',
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              if (_loading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_savedVehicles.isNotEmpty) ...[
                ..._savedVehicles.map(
                  (v) => SavedVehicleTile(
                    vehicle: v,
                    busy: _busy,
                    onSelect: () => _selectVehicle(v),
                    onDelete: () => _deleteVehicle(v),
                  ),
                ),
                const SizedBox(height: 10),
              ],
              if (!_adding)
                QuickVehicleCategoryPicker(
                  selected: _selectedCategory,
                  onSelect: (c) => setState(() => _selectedCategory = c),
                ),
              if (_adding) _buildAddForm(),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(
                  _error!,
                  style: const TextStyle(color: SunvineColors.error),
                ),
              ],
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: _busy
                          ? null
                          : () => setState(() {
                              _adding = !_adding;
                              _error = null;
                            }),
                      child: Text(
                        _adding ? 'Cancel' : '+ Add Vehicle',
                        style: const TextStyle(
                          color: SunvineColors.primary,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: PrimaryButton(
                      label: _adding ? 'Save EV' : 'Apply',
                      onPressed: _busy
                          ? null
                          : _adding
                          ? _saveNewVehicle
                          : () {
                              widget.onApply(_selectedCategory);
                              Navigator.of(context).pop();
                            },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAddForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          children: ['2W', '4W'].map((t) {
            return ChoiceChip(
              label: Text(t == '2W' ? '2-Wheeler' : '4-Wheeler'),
              selected: _newType == t,
              onSelected: (_) => setState(() {
                _newType = t;
                _newConnector = t == '2W' ? 'Type2' : 'CCS2';
              }),
            );
          }).toList(),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _modelController,
          decoration: const InputDecoration(
            labelText: 'Make & Model (e.g. Tata Nexon EV / Ather 450X)',
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          children: ['CCS2', 'Type2', 'Bharat DC-001'].map((conn) {
            return ChoiceChip(
              label: Text(conn),
              selected: _newConnector == conn,
              onSelected: (_) => setState(() => _newConnector = conn),
            );
          }).toList(),
        ),
      ],
    );
  }
}
