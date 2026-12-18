import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_tokens.dart';
import '../../discovery/presentation/screens/map_home_screen.dart';
import '../../wallet/presentation/wallet_screen.dart';
import 'buzz_screen.dart';
import 'trips_screen.dart';

class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _tabIndex = 0;

  static const _screens = [
    MapHomeScreen(),
    WalletScreen(),
    BuzzScreen(),
    TripsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _tabIndex, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        backgroundColor: SunvineColors.canvas,
        indicatorColor: SunvineColors.primary.withValues(alpha: 0.24),
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map_rounded, color: SunvineColors.navy),
            label: 'Map',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(
              Icons.account_balance_wallet_rounded,
              color: SunvineColors.navy,
            ),
            label: 'Wallet',
          ),
          NavigationDestination(
            icon: Icon(Icons.travel_explore_outlined),
            selectedIcon: Icon(
              Icons.travel_explore_rounded,
              color: SunvineColors.navy,
            ),
            label: 'Buzz',
          ),
          NavigationDestination(
            icon: Icon(Icons.alt_route_rounded),
            selectedIcon: Icon(
              Icons.alt_route_rounded,
              color: SunvineColors.navy,
            ),
            label: 'Trips',
          ),
        ],
      ),
    );
  }
}
