import 'package:flutter_starter/app/starter_app.dart';
import 'package:flutter_starter/features/markets/data/mock_market_repository.dart';
import 'package:flutter_starter/features/markets/domain/market_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('mock candles align with their interval and final quote', () {
    const repository = MockMarketRepository();
    for (final kind in MarketKind.values) {
      for (final quote in repository.quotes(kind, 3)) {
        expect(quote.perpetual != null, kind == MarketKind.perpetual);
        for (final interval in CandleInterval.values) {
          final candles = repository.candles(quote, interval, 3);
          expect(candles, hasLength(32));
          expect(candles.last.close, quote.price);
          for (final (index, candle) in candles.indexed) {
            expect(candle.high, greaterThanOrEqualTo(candle.open));
            expect(candle.high, greaterThanOrEqualTo(candle.close));
            expect(candle.low, lessThanOrEqualTo(candle.open));
            expect(candle.low, lessThanOrEqualTo(candle.close));
            expect(
              candle.opensAt.millisecondsSinceEpoch %
                  interval.duration.inMilliseconds,
              0,
            );
            if (index > 0) {
              expect(
                candle.opensAt.difference(candles[index - 1].opensAt),
                interval.duration,
              );
            }
          }
        }
      }
    }
  });

  testWidgets('mobile markets search, detail, chart and scoped watchlist', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const StarterApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('nav-markets')));
    await tester.pumpAndSettle();
    expect(find.text('Mock data · 12:00 UTC'), findsOneWidget);

    final search = find.byKey(const Key('market-search'));
    await tester.enterText(search, 'ethereum');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('market-row-BTC')), findsNothing);
    final eth = find.byKey(const Key('market-row-ETH'));
    await tester.tap(eth);
    await tester.pumpAndSettle();
    expect(find.text('Mark price'), findsNothing);
    await tester.tap(find.text('4H'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('market-candle-time')), findsOneWidget);
    await tester.tap(find.byKey(const Key('market-detail-watch')));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Remove from watchlist'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('market-watchlist')));
    await tester.pumpAndSettle();
    expect(eth, findsOneWidget);
    await tester.tap(find.text('Perpetual'));
    await tester.pumpAndSettle();
    expect(find.text('No matching assets'), findsOneWidget);
    await tester.tap(find.byKey(const Key('market-watchlist')));
    await tester.pumpAndSettle();
    await tester.tap(eth);
    await tester.pumpAndSettle();
    expect(find.text('Mark price'), findsOneWidget);
    expect(find.text('Funding rate'), findsOneWidget);
    expect(find.byTooltip('Add to watchlist'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('desktop shows an inline detail and advances mock quotes', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1280, 980);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const StarterApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('rail-markets')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('market-detail')), findsOneWidget);
    await tester.tap(find.byKey(const Key('market-next-frame')));
    await tester.pumpAndSettle();
    expect(find.text('Mock data · 12:01 UTC'), findsOneWidget);

    await tester.tap(find.text('Perpetual'));
    await tester.pumpAndSettle();
    expect(find.text('Index price'), findsOneWidget);
    expect(find.text('Open interest'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
