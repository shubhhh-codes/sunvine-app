import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sunvine_ev/features/discovery/data/prototype_stations.dart';
import 'package:sunvine_ev/features/discovery/presentation/controllers/map_discovery_controller.dart';
import 'package:sunvine_ev/features/home/presentation/root_shell.dart';
import 'package:sunvine_ev/features/home/presentation/widgets/sunvine_bottom_nav_bar.dart';

void main() {
  testWidgets('system back unwinds map flow stages before exiting', (
    tester,
  ) async {
    final controller = MapDiscoveryController(
      initialStations: prototypeStations,
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(home: RootShell(discoveryController: controller)),
    );

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));

    controller.openListStage();
    await tester.pump();
    expect(controller.flowStage, MapFlowStage.list);

    controller.openDetailStage(prototypeStations.first.id);
    await tester.pump();
    expect(controller.flowStage, MapFlowStage.detail);

    // Back #1: detail -> list (maybePop returns true because PopScope handled it)
    final popped1 = await navigator.maybePop();
    await tester.pump();
    expect(popped1, isTrue);
    expect(find.byType(RootShell), findsOneWidget);
    expect(controller.flowStage, MapFlowStage.list);

    // Back #2: list -> home
    final popped2 = await navigator.maybePop();
    await tester.pump();
    expect(popped2, isTrue);
    expect(find.byType(RootShell), findsOneWidget);
    expect(controller.flowStage, MapFlowStage.home);

    // At root home with empty tab history, PopScope allows exit.
    final popScope = tester.widget<PopScope<Object?>>(
      find.byWidgetPredicate((w) => w is PopScope),
    );
    expect(popScope.canPop, isTrue);
  });

  testWidgets('system back steps through tab history before exiting', (
    tester,
  ) async {
    final controller = MapDiscoveryController(
      initialStations: prototypeStations,
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(home: RootShell(discoveryController: controller)),
    );

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));

    int currentTab() => tester
        .widget<SunvineBottomNavBar>(find.byType(SunvineBottomNavBar))
        .currentIndex;

    // Map(0) -> Wallet(1) -> Sessions(2) -> Buzz(3)
    await tester.tap(find.text('Wallet'));
    await tester.pump();
    expect(currentTab(), 1);

    await tester.tap(find.text('Sessions'));
    await tester.pump();
    expect(currentTab(), 2);

    await tester.tap(find.text('Buzz'));
    await tester.pump();
    expect(currentTab(), 3);

    // Back #1: Buzz -> Sessions (maybePop returns true because PopScope handled it)
    expect(await navigator.maybePop(), isTrue);
    await tester.pump();
    expect(find.byType(RootShell), findsOneWidget);
    expect(currentTab(), 2);

    // Back #2: Sessions -> Wallet
    expect(await navigator.maybePop(), isTrue);
    await tester.pump();
    expect(find.byType(RootShell), findsOneWidget);
    expect(currentTab(), 1);

    // Back #3: Wallet -> Map
    expect(await navigator.maybePop(), isTrue);
    await tester.pump();
    expect(find.byType(RootShell), findsOneWidget);
    expect(currentTab(), 0);

    // At Map home, PopScope now allows exit.
    final popScope = tester.widget<PopScope<Object?>>(
      find.byWidgetPredicate((w) => w is PopScope),
    );
    expect(popScope.canPop, isTrue);
  });
}
