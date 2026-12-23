import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sunvine_ev/features/discovery/presentation/widgets/station_brand_badge.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    home: Scaffold(body: Center(child: child)),
  );
}

void main() {
  testWidgets('renders network image from API logoUrl without text marks', (
    tester,
  ) async {
    const url = 'https://www.google.com/s2/favicons?domain=statiq.in&sz=128';
    await tester.pumpWidget(
      _wrap(
        const StationBrandBadge(
          stationName: 'Statiq Hub',
          isSunvineOwned: false,
          logoUrl: url,
        ),
      ),
    );
    expect(find.byType(Text), findsNothing);
    final image = tester.widget<Image>(find.byType(Image));
    expect(image.image, isA<NetworkImage>().having((n) => n.url, 'url', url));
  });

  testWidgets('missing or invalid logoUrl falls back to minimal pump icon', (
    tester,
  ) async {
    for (final url in const <String?>[null, '', '   ', 'assets/logo.png']) {
      await tester.pumpWidget(
        _wrap(
          StationBrandBadge(
            stationName: 'IndianOil',
            isSunvineOwned: false,
            logoUrl: url,
          ),
        ),
      );
      expect(find.byType(Image), findsNothing, reason: 'url=$url');
      expect(find.byType(Text), findsNothing, reason: 'url=$url');
      expect(
        find.byIcon(Icons.local_gas_station_rounded),
        findsOneWidget,
        reason: 'url=$url',
      );
    }
  });

  testWidgets('sunvine-owned stations render signature bolt badge', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const StationBrandBadge(
          stationName: 'Sunvine Solar Hub',
          isSunvineOwned: true,
          logoUrl: 'https://example.com/ignored.png',
        ),
      ),
    );
    expect(find.byType(Image), findsNothing);
    expect(find.byType(Text), findsNothing);
    expect(find.byIcon(Icons.bolt_rounded), findsOneWidget);
  });
}
