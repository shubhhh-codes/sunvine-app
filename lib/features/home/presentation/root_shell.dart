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
import 'widgets/sunvine_bottom_nav_bar.dart';

class RootShell extends StatefulWidget {
  const RootShell({this.discoveryController, super.key});

  final MapDiscoveryController? discoveryController;

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  late final MapDiscoveryController _discoveryController;
  late final bool _ownsController;
  final List<int> _tabHistory = [];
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
    _ownsController = widget.discoveryController == null;
    _discoveryController =
        widget.discoveryController ?? MapDiscoveryController();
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

  void _selectTab(int nextIndex) {
    if (nextIndex == _tabIndex) {
      if (nextIndex == 0 &&
          _discoveryController.flowStage != MapFlowStage.home) {
        _discoveryController.setListView(false);
      }
      return;
    }
    setState(() {
      if (nextIndex == 0) {
        _tabHistory.clear();
      } else {
        if (_tabHistory.isEmpty || _tabHistory.last != _tabIndex) {
          _tabHistory.add(_tabIndex);
          if (_tabHistory.length > 10) {
            _tabHistory.removeAt(0);
          }
        }
      }
      _tabIndex = nextIndex;
    });
  }

  void _handleBackPress() {
    if (_tabIndex == 0 && _discoveryController.flowStage != MapFlowStage.home) {
      _discoveryController.popFlowStage();
      return;
    }
    if (_tabHistory.isNotEmpty) {
      final previousTab = _tabHistory.removeLast();
      setState(() => _tabIndex = previousTab);
      return;
    }
    if (_tabIndex != 0) {
      setState(() => _tabIndex = 0);
    }
  }

  @override
  void dispose() {
    if (_ownsController) _discoveryController.dispose();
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
      child: AnimatedBuilder(
        animation: _discoveryController,
        builder: (context, _) {
          final hideBar =
              _tabIndex == 0 &&
              _discoveryController.flowStage != MapFlowStage.home;
          final canPopRoot =
              _tabIndex == 0 &&
              _discoveryController.flowStage == MapFlowStage.home &&
              _tabHistory.isEmpty;
          return PopScope(
            canPop: canPopRoot,
            onPopInvokedWithResult: (didPop, _) {
              if (didPop) return;
              _handleBackPress();
            },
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
                          onDestinationSelected: _selectTab,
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
                              icon: const Icon(
                                Icons.account_balance_wallet_outlined,
                              ),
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
              bottomNavigationBar: (useRail || hideBar)
                  ? null
                  : SunvineBottomNavBar(
                      currentIndex: _tabIndex,
                      onTap: _selectTab,
                    ),
            ),
          );
        },
      ),
    );
  }
}
