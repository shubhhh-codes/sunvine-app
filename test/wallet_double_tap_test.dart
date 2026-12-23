import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sunvine_ev/features/wallet/presentation/add_credits_sheet.dart';
import 'package:sunvine_ev/features/wallet/presentation/wallet_header.dart';

void main() {
  testWidgets('AddCreditsSheet blocks double-tap while top-up is in flight', (
    tester,
  ) async {
    var calls = 0;
    final completer = Completer<bool>();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AddCreditsSheet(
            onAdded: (_) {
              calls++;
              return completer.future;
            },
          ),
        ),
      ),
    );

    await tester.tap(find.textContaining('Proceed to Pay'));
    await tester.pump();
    await tester.tap(find.text('Starting Checkout...'));
    await tester.pump();

    expect(calls, 1);
    expect(find.text('Starting Checkout...'), findsOneWidget);

    completer.complete(true);
    await tester.pumpAndSettle();
  });

  testWidgets('AddCreditsSheet shows error for non-positive amount', (
    tester,
  ) async {
    var calls = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AddCreditsSheet(
            onAdded: (_) async {
              calls++;
              return true;
            },
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), '0');
    await tester.tap(find.textContaining('Proceed to Pay'));
    await tester.pump();

    expect(calls, 0);
    expect(find.text('Enter a valid amount greater than ₹0.'), findsOneWidget);
  });

  testWidgets('WalletHeader ignores taps when topupBusy is true', (
    tester,
  ) async {
    var taps = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WalletHeader(
            availableRupees: 100,
            heldRupees: 0,
            topupBusy: true,
            onAddCredits: () => taps++,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Processing...'));
    await tester.pump();

    expect(taps, 0);
  });
}
