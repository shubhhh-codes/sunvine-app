import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../core/network/sunvine_api_client.dart';
import '../../../shared/widgets/sunvine_widgets.dart';
import '../../auth/data/auth_session_store.dart';
import '../../auth/presentation/login_screen.dart';
import '../../discovery/presentation/sheets/vehicle_sheet.dart';
import '../../history/presentation/sessions_screen.dart';
import '../data/profile_repository.dart';
import 'miles_membership_screen.dart';
import 'profile_hub_widgets.dart';
import 'sparky_assistant_screen.dart';

class ProfileHubScreen extends StatefulWidget {
  const ProfileHubScreen({super.key});

  @override
  State<ProfileHubScreen> createState() => _ProfileHubScreenState();
}

class _ProfileHubScreenState extends State<ProfileHubScreen> {
  final ProfileRepository _repo = ProfileRepository();
  UserProfileModel? _profile;
  List<UserVehicleModel> _vehicles = const [];
  String? _storedPhone;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final phone = await const AuthSessionStore().readPhone();
    if (mounted) setState(() => _storedPhone = phone);
    try {
      final snap = await _repo.getProfile();
      if (!mounted) return;
      setState(() {
        _profile = snap.user;
        _vehicles = snap.vehicles;
      });
    } on SunvineApiException {
      // Keep stored phone visible when offline.
    }
  }

  Future<void> _editName() async {
    final ctrl = TextEditingController(text: _profile?.fullName ?? '');
    final updated = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Update Name'),
        content: TextField(
          controller: ctrl,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Full Name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(ctrl.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (updated == null || updated.length < 2) return;
    setState(() => _busy = true);
    try {
      final user = await _repo.updateName(updated);
      if (!mounted) return;
      setState(() => _profile = user);
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Profile name updated')));
    } on SunvineApiException catch (err) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(err.message)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openVehicles(UserVehicleModel? defaultVehicle) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => VehicleSheet(
        initialVehicle: defaultVehicle?.categoryLabel ?? '4-Wheeler',
        onApply: (_) {},
      ),
    );
    _load();
  }

  Future<void> _deleteAccount() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Account?'),
        content: const Text(
          'This permanently closes your Sunvine EV profile and removes saved vehicles. Active charging sessions or pending wallet holds must be settled first.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(
              'Delete Forever',
              style: TextStyle(color: SunvineColors.error),
            ),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    setState(() => _busy = true);
    try {
      await _repo.deleteAccount();
      await const AuthSessionStore().clearSession();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
        (_) => false,
      );
    } on SunvineApiException catch (err) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(err.message)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = SunvinePalette.of(context);
    final name = _profile?.displayName ?? 'Sunvine Rider';
    final phone = _profile?.phone ?? _storedPhone ?? 'Signed in';
    final defaultVehicle = _vehicles.where((v) => v.isDefault).firstOrNull;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            ProfileHeaderBanner(
              name: name,
              phone: phone,
              busy: _busy,
              onBack: () => Navigator.of(context).pop(),
              onEditName: _editName,
            ),
            ResponsiveContent(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MilesBannerCard(
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const MilesMembershipScreen(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        ProfileQuickTile(
                          icon: Icons.receipt_long_rounded,
                          label: 'Sessions',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const SessionsScreen(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        ProfileQuickTile(
                          icon: Icons.directions_car_rounded,
                          label: 'Vehicles',
                          onTap: () => _openVehicles(defaultVehicle),
                        ),
                        const SizedBox(width: 10),
                        ProfileQuickTile(
                          icon: Icons.support_agent_rounded,
                          label: 'Help',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const SparkyAssistantScreen(),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    const SunvineThemeSelector(),
                    const SizedBox(height: 18),
                    Text(
                      'Account',
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Card(
                      elevation: 0,
                      color: p.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(SunvineRadii.card),
                        side: BorderSide(color: p.border),
                      ),
                      child: Column(
                        children: [
                          ListTile(
                            leading: const Icon(Icons.two_wheeler_rounded),
                            title: const Text('My EV Vehicles'),
                            subtitle: Text(
                              defaultVehicle != null
                                  ? '${defaultVehicle.makeModel} (${defaultVehicle.connectorType})'
                                  : '${_vehicles.length} saved',
                            ),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () => _openVehicles(defaultVehicle),
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: const Icon(
                              Icons.delete_forever_outlined,
                              color: SunvineColors.error,
                            ),
                            title: const Text(
                              'Delete Account',
                              style: TextStyle(color: SunvineColors.error),
                            ),
                            onTap: _busy ? null : _deleteAccount,
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: const Icon(
                              Icons.logout_rounded,
                              color: SunvineColors.error,
                            ),
                            title: const Text(
                              'Logout',
                              style: TextStyle(color: SunvineColors.error),
                            ),
                            onTap: () async {
                              await const AuthSessionStore().clearSession();
                              if (!context.mounted) return;
                              Navigator.of(context).pushAndRemoveUntil(
                                MaterialPageRoute<void>(
                                  builder: (_) => const LoginScreen(),
                                ),
                                (_) => false,
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: MediaQuery.paddingOf(context).bottom + 12),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
