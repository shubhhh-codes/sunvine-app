import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/platform/sunvine_platform_bridge.dart';
import '../../charging/presentation/qr_scanner_screen.dart';
import '../../discovery/presentation/controllers/map_discovery_controller.dart';
import '../../discovery/presentation/screens/map_home_screen.dart';
import '../../history/presentation/sessions_screen.dart';
import '../../wallet/presentation/wallet_screen.dart';
import 'buzz_screen.dart';
import 'trips_screen.dart';

class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  final MapDiscoveryController _discoveryController = MapDiscoveryController();
  int _tabIndex = 0;

  static const _screens = [
    MapHomeScreen(),
    WalletScreen(),
    SessionsScreen(),
    BuzzScreen(),
    TripsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _initDeepLinks();
  }

  Future<void> _initDeepLinks() async {
    SunvinePlatformBridge.setDeepLinkListener(_openChargeCode);
    final initialCode = await SunvinePlatformBridge.getInitialChargeCode();
    if (initialCode != null && mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _openChargeCode(initialCode);
      });
    }
  }

  void _openChargeCode(String code) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => QrScannerScreen(initialQrCode: code),
      ),
    );
  }

  @override
  void dispose() {
    _discoveryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = SunvinePalette.of(context);
    final useRail = MediaQuery.sizeOf(context).width > 840;
    final body = IndexedStack(index: _tabIndex, children: _screens);
    final selectedIconColor = palette.isDark
        ? SunvineColors.primary
        : SunvineColors.navy;

    return MapDiscoveryScope(
      controller: _discoveryController,
      child: Scaffold(
        body: useRail
            ? Row(
                children: [
                  NavigationRail(
                    minWidth: 72,
                    selectedIndex: _tabIndex,
                    backgroundColor: palette.surface,
                    indicatorColor: SunvineColors.primary.withValues(
                      alpha: 0.24,
                    ),
                    labelType: NavigationRailLabelType.all,
                    onDestinationSelected: (i) => setState(() => _tabIndex = i),
                    destinations: [
                      NavigationRailDestination(
                        icon: const Icon(Icons.map_outlined),
                        selectedIcon: Icon(
                          Icons.map_rounded,
                          color: selectedIconColor,
                        ),
                        label: const Text('Map'),
                      ),
                      NavigationRailDestination(
                        icon: const Icon(Icons.account_balance_wallet_outlined),
                        selectedIcon: Icon(
                          Icons.account_balance_wallet_rounded,
                          color: selectedIconColor,
                        ),
                        label: const Text('Wallet'),
                      ),
                      NavigationRailDestination(
                        icon: const Icon(Icons.ev_station_outlined),
                        selectedIcon: Icon(
                          Icons.ev_station_rounded,
                          color: selectedIconColor,
                        ),
                        label: const Text('Sessions'),
                      ),
                      NavigationRailDestination(
                        icon: const Icon(Icons.travel_explore_outlined),
                        selectedIcon: Icon(
                          Icons.travel_explore_rounded,
                          color: selectedIconColor,
                        ),
                        label: const Text('Buzz'),
                      ),
                      NavigationRailDestination(
                        icon: const Icon(Icons.alt_route_rounded),
                        selectedIcon: Icon(
                          Icons.alt_route_rounded,
                          color: selectedIconColor,
                        ),
                        label: const Text('Trips'),
                      ),
                    ],
                  ),
                  VerticalDivider(width: 1, color: palette.border),
                  Expanded(child: body),
                ],
              )
            : body,
        bottomNavigationBar: useRail
            ? null
            : NavigationBar(
                height: 58,
                selectedIndex: _tabIndex,
                backgroundColor: palette.surface,
                indicatorColor: SunvineColors.primary.withValues(alpha: 0.24),
                onDestinationSelected: (i) => setState(() => _tabIndex = i),
                destinations: [
                  NavigationDestination(
                    icon: const Icon(Icons.map_outlined),
                    selectedIcon: Icon(
                      Icons.map_rounded,
                      color: selectedIconColor,
                    ),
                    label: 'Map',
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.account_balance_wallet_outlined),
                    selectedIcon: Icon(
                      Icons.account_balance_wallet_rounded,
                      color: selectedIconColor,
                    ),
                    label: 'Wallet',
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.ev_station_outlined),
                    selectedIcon: Icon(
                      Icons.ev_station_rounded,
                      color: selectedIconColor,
                    ),
                    label: 'Sessions',
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.travel_explore_outlined),
                    selectedIcon: Icon(
                      Icons.travel_explore_rounded,
                      color: selectedIconColor,
                    ),
                    label: 'Buzz',
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.alt_route_rounded),
                    selectedIcon: Icon(
                      Icons.alt_route_rounded,
                      color: selectedIconColor,
                    ),
                    label: 'Trips',
                  ),
                ],
              ),
      ),
    );
  }
}
