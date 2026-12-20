import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../shared/widgets/sunvine_widgets.dart';
import '../../auth/data/auth_session_store.dart';
import '../../auth/presentation/login_screen.dart';
import '../../history/presentation/sessions_screen.dart';
import 'miles_membership_screen.dart';
import 'sparky_assistant_screen.dart';

class ProfileHubScreen extends StatelessWidget {
  const ProfileHubScreen({super.key});

  void _pushSimple(BuildContext context, String title, IconData icon) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SimpleTabEmptyScreen(title: title, icon: icon),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(16, topPad + 10, 16, 18),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    SunvineColors.greenHeaderStart,
                    SunvineColors.greenHeaderEnd,
                  ],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(
                          Icons.arrow_back_rounded,
                          color: SunvineColors.navy,
                        ),
                      ),
                      const CircleAvatar(
                        radius: 22,
                        backgroundColor: Colors.white,
                        child: Text(
                          'S',
                          style: TextStyle(
                            color: SunvineColors.navy,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Shubh',
                              style: TextStyle(
                                color: SunvineColors.navy,
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '+91 98765 43210',
                              style: TextStyle(
                                color: SunvineColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Your GREEN journey starts today 🌿',
                    style: TextStyle(
                      color: SunvineColors.navy,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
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
                        _QuickTile(
                          icon: Icons.receipt_long_rounded,
                          label: 'Sessions',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const SessionsScreen(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        _QuickTile(
                          icon: Icons.local_offer_rounded,
                          label: 'Offers',
                          onTap: () => _pushSimple(
                            context,
                            'Coupons',
                            Icons.local_offer_outlined,
                          ),
                        ),
                        const SizedBox(width: 10),
                        _QuickTile(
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
                      'Manage',
                      style: TextStyle(
                        color: SunvinePalette.of(context).textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Card(
                      elevation: 0,
                      color: SunvinePalette.of(context).surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(SunvineRadii.card),
                        side: BorderSide(
                          color: SunvinePalette.of(context).border,
                        ),
                      ),
                      child: Column(
                        children: [
                          ListTile(
                            leading: const Icon(Icons.charging_station_rounded),
                            title: const Text('Devices'),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () => _pushSimple(
                              context,
                              'Devices',
                              Icons.charging_station_rounded,
                            ),
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: const Icon(Icons.two_wheeler_rounded),
                            title: const Text('Vehicle'),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () => _pushSimple(
                              context,
                              'Manage Vehicle',
                              Icons.two_wheeler_rounded,
                            ),
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: const Icon(Icons.calendar_today_rounded),
                            title: const Text('Reservations'),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () => _pushSimple(
                              context,
                              'Reservations',
                              Icons.calendar_month_rounded,
                            ),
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

class _QuickTile extends StatelessWidget {
  const _QuickTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = SunvinePalette.of(context);
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: p.border),
          ),
          child: Column(
            children: [
              Icon(icon, color: p.textPrimary),
              const SizedBox(height: 8),
              Text(
                label,
                style: TextStyle(
                  color: p.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
