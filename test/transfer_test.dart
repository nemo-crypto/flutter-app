import 'package:flutter_starter/features/transfer/transfer_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('exact cents, no rounding or scientific notation', () {
    expect(parseCents('0.09'), 9);
    expect(parseCents('10.1'), 1010);
    for (final value in ['', '01', '-1', '1e3', '1.003', '10000000']) {
      expect(parseCents(value), isNull);
    }
  });
  testWidgets('lost receipt locks submission and settles once', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: TransferPage()));
    await tester.tap(find.text('timeout'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Review transfer'));
    await tester.tap(find.text('Review transfer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simulate signing'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Review transfer'), findsNothing);
    final receipt = find.text('Check receipt #1');
    await tester.ensureVisible(receipt);
    await tester.tap(receipt);
    await tester.pumpAndSettle();
    expect(find.text(r'Demo USD · $75.00'), findsOneWidget);
    expect(receipt, findsNothing);
  });
  testWidgets('small screen, large type, invalid debit and cancellation', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(
            size: Size(320, 568),
            textScaler: TextScaler.linear(1.4),
          ),
          child: TransferPage(),
        ),
      ),
    );
    final amount = find.byType(TextField);
    await tester.enterText(amount, '100.01');
    await tester.pumpAndSettle();
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    await tester.enterText(amount, '0.26');
    await tester.pumpAndSettle();
    final review = find.text('Review transfer');
    await tester.ensureVisible(review);
    await tester.pumpAndSettle();
    await tester.tap(review);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Not signed · No debit'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
