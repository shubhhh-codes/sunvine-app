import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sunvine_ev/features/discovery/data/prototype_stations.dart';
import 'package:sunvine_ev/features/discovery/presentation/screens/station_detail_screen.dart';
import 'package:sunvine_ev/features/home/presentation/root_shell.dart';

Widget _buildAtSize({
  required Size size,
  double textScale = 1.0,
  List<DisplayFeature> displayFeatures = const [],
}) {
  return MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(
        size: size,
        textScaler: TextScaler.linear(textScale),
        displayFeatures: displayFeatures,
      ),
      child: const RootShell(),
    ),
  );
}

void main() {
  for (final scale in [1.0, 1.3]) {
    testWidgets('360x800 compact peek at scale $scale has no overflow', (
      tester,
    ) async {
      await tester.pumpWidget(
        _buildAtSize(size: const Size(360, 800), textScale: scale),
      );
      await tester.pump();

      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);
      expect(find.text('Scan & Charge'), findsOneWidget);
      expect(find.textContaining('Sunvine ('), findsOneWidget);
      expect(find.byType(DraggableScrollableSheet), findsOneWidget);
      expect(find.text('Navigate'), findsNothing);
      expect(find.text('Start'), findsNothing);
    });

    testWidgets('412x915 large phone at scale $scale shows Sunvine Only', (
      tester,
    ) async {
      await tester.pumpWidget(
        _buildAtSize(size: const Size(412, 915), textScale: scale),
      );
      await tester.pump();

      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.textContaining('Sunvine Only ('), findsOneWidget);
      expect(find.byType(DraggableScrollableSheet), findsOneWidget);
    });

    testWidgets('700x850 medium keeps NavigationBar and two panes at $scale', (
      tester,
    ) async {
      await tester.pumpWidget(
        _buildAtSize(size: const Size(700, 850), textScale: scale),
      );
      await tester.pump();

      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);
      expect(find.byType(DraggableScrollableSheet), findsNothing);
      expect(find.text('Scan & Charge'), findsOneWidget);
    });

    testWidgets('1000x800 expanded shows NavigationRail and panel at $scale', (
      tester,
    ) async {
      await tester.pumpWidget(
        _buildAtSize(size: const Size(1000, 800), textScale: scale),
      );
      await tester.pump();

      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
      expect(find.byType(DraggableScrollableSheet), findsNothing);
    });
  }

  testWidgets('StationDetailScreen header has no overflow at 1.3 text scale', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 800),
            padding: EdgeInsets.only(top: 32),
            textScaler: TextScaler.linear(1.3),
          ),
          child: StationDetailScreen(station: prototypeStations.first),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Sunvine Network Charger'), findsOneWidget);
  });

  testWidgets('tabletop DisplayFeature places map above hinge and list below', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(700, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const hinge = DisplayFeature(
      bounds: Rect.fromLTWH(0, 390, 700, 20),
      type: DisplayFeatureType.hinge,
      state: DisplayFeatureState.postureHalfOpened,
    );
    await tester.pumpWidget(
      _buildAtSize(size: const Size(700, 800), displayFeatures: const [hinge]),
    );
    await tester.pump();

    expect(find.byType(DraggableScrollableSheet), findsNothing);
    expect(find.text('Scan & Charge'), findsOneWidget);
    expect(find.text('Sunvine Solar Hub — Kalawad Rd'), findsOneWidget);
  });
}
