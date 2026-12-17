import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_tokens.dart';
import '../../discovery/presentation/map_home_screen.dart';
import '../../wallet/presentation/wallet_screen.dart';
import 'buzz_screen.dart';
import 'shop_screen.dart';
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
    ShopScreen(),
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
        indicatorColor: SunvineColors.muted,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map_rounded, color: SunvineColors.navy),
            label: 'Map',
          ),
          const NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(
              Icons.account_balance_wallet_rounded,
              color: SunvineColors.navy,
            ),
            label: 'Wallet',
          ),
          NavigationDestination(
            icon: Badge(
              label: const Text('Offers'),
              backgroundColor: SunvineColors.primary,
              child: const Icon(Icons.shopping_bag_outlined),
            ),
            selectedIcon: const Icon(
              Icons.shopping_bag_rounded,
              color: SunvineColors.navy,
            ),
            label: 'Shop',
          ),
          const NavigationDestination(
            icon: Icon(Icons.public_outlined),
            selectedIcon: Icon(Icons.public_rounded, color: SunvineColors.navy),
            label: 'Buzz',
          ),
          const NavigationDestination(
            icon: Icon(Icons.route_outlined),
            selectedIcon: Icon(Icons.route_rounded, color: SunvineColors.navy),
            label: 'Trips',
          ),
        ],
      ),
    );
  }
}
