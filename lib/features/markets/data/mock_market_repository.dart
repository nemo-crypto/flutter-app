import 'dart:math' as math;

import '../domain/market_models.dart';

/// 固定场景可以重复比较现货、永续和不同周期的图表。
class MockMarketRepository {
  const MockMarketRepository();

  static const frameCount = 12;

  static const _assets = [
    (
      symbol: 'BTC',
      name: 'Bitcoin',
      price: 67428.80,
      change: 2.84,
      volume: 28.42,
      precision: 2,
    ),
    (
      symbol: 'ETH',
      name: 'Ethereum',
      price: 3512.64,
      change: 1.62,
      volume: 12.86,
      precision: 2,
    ),
    (
      symbol: 'SOL',
      name: 'Solana',
      price: 158.72,
      change: 4.38,
      volume: 3.48,
      precision: 2,
    ),
    (
      symbol: 'BNB',
      name: 'BNB',
      price: 598.46,
      change: -0.72,
      volume: .97,
      precision: 2,
    ),
    (
      symbol: 'XRP',
      name: 'XRP',
      price: .5248,
      change: -1.28,
      volume: 1.25,
      precision: 4,
    ),
    (
      symbol: 'DOGE',
      name: 'Dogecoin',
      price: .14328,
      change: -2.16,
      volume: .82,
      precision: 5,
    ),
    (
      symbol: 'AVAX',
      name: 'Avalanche',
      price: 36.42,
      change: 3.18,
      volume: .47,
      precision: 2,
    ),
    (
      symbol: 'LINK',
      name: 'Chainlink',
      price: 16.82,
      change: -.34,
      volume: .39,
      precision: 2,
    ),
  ];

  DateTime timestamp(int frame) =>
      DateTime.utc(2026, 6, 15, 12).add(Duration(minutes: frame));

  List<MarketQuote> quotes(MarketKind kind, int frame) {
    final isPerpetual = kind == MarketKind.perpetual;
    return [
      for (final (index, asset) in _assets.indexed)
        _quote(index, asset, kind, frame, isPerpetual),
    ];
  }

  MarketQuote _quote(
    int index,
    ({
      String symbol,
      String name,
      double price,
      double change,
      double volume,
      int precision,
    })
    asset,
    MarketKind kind,
    int frame,
    bool isPerpetual,
  ) {
    final drift = (math.sin(frame * .76 + index) - math.sin(index)) * .003;
    final indexPrice = asset.price * (1 + drift);
    final price = indexPrice * (isPerpetual ? 1.0012 : 1.0);
    final change = asset.change + drift * 100 + (isPerpetual ? .16 : 0);
    final previous = price / (1 + change / 100);
    final volume = asset.volume * 1e9 * (isPerpetual ? 2.3 : 1.0);
    return MarketQuote(
      id: (kind: kind, symbol: asset.symbol),
      name: asset.name,
      price: price,
      changePercent: change,
      high24h: math.max(price, previous) * 1.009,
      low24h: math.min(price, previous) * .992,
      volume24h: volume,
      precision: asset.precision,
      perpetual: isPerpetual
          ? PerpetualMetrics(
              markPrice: indexPrice * 1.0008,
              indexPrice: indexPrice,
              fundingRatePercent:
                  (index.isEven ? 1 : -1) * (.008 + index * .001),
              openInterest: volume * .22,
            )
          : null,
    );
  }

  List<MarketCandle> candles(
    MarketQuote quote,
    CandleInterval interval,
    int frame,
  ) {
    const count = 32;
    final end = timestamp(frame);
    final bucketMs = interval.duration.inMilliseconds;
    final lastOpen = DateTime.fromMillisecondsSinceEpoch(
      end.millisecondsSinceEpoch ~/ bucketMs * bucketMs,
      isUtc: true,
    );
    final seed = quote.id.symbol.codeUnits.fold<int>(
      0,
      (sum, char) => sum + char,
    );
    final swing = switch (interval) {
      CandleInterval.hour => .012,
      CandleInterval.fourHours => .024,
      CandleInterval.day => .048,
    };
    double sample(int index) {
      final progress = index / count;
      final direction = quote.changePercent < 0 ? -1 : 1;
      final movement = direction * (progress - 1) * swing * 2;
      final noise =
          (math.sin(index * .73 + seed) - math.sin(count * .73 + seed)) *
          swing *
          .3;
      return quote.price * (1 + movement + noise);
    }

    return List.generate(count, (index) {
      final open = sample(index);
      final close = sample(index + 1);
      final wick =
          quote.price * swing * (.12 + .08 * math.sin(index + seed).abs());
      return MarketCandle(
        opensAt: lastOpen.subtract(interval.duration * (count - index - 1)),
        open: open,
        high: math.max(open, close) + wick,
        low: math.min(open, close) - wick,
        close: close,
      );
    }, growable: false);
  }
}
