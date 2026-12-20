enum MarketKind {
  spot('Spot'),
  perpetual('Perpetual');

  const MarketKind(this.label);

  final String label;
}

enum CandleInterval {
  hour('1H', Duration(hours: 1)),
  fourHours('4H', Duration(hours: 4)),
  day('1D', Duration(days: 1));

  const CandleInterval(this.label, this.duration);

  final String label;
  final Duration duration;
}

typedef MarketId = ({MarketKind kind, String symbol});

class MarketQuote {
  const MarketQuote({
    required this.id,
    required this.name,
    required this.price,
    required this.changePercent,
    required this.high24h,
    required this.low24h,
    required this.volume24h,
    required this.precision,
    this.perpetual,
  });

  final MarketId id;
  final String name;
  final double price;
  final double changePercent;
  final double high24h;
  final double low24h;
  final double volume24h;
  final int precision;
  final PerpetualMetrics? perpetual;
}

class PerpetualMetrics {
  const PerpetualMetrics({
    required this.markPrice,
    required this.indexPrice,
    required this.fundingRatePercent,
    required this.openInterest,
  });

  final double markPrice;
  final double indexPrice;
  final double fundingRatePercent;
  final double openInterest;
}

class MarketCandle {
  const MarketCandle({
    required this.opensAt,
    required this.open,
    required this.high,
    required this.low,
    required this.close,
  });

  final DateTime opensAt;
  final double open;
  final double high;
  final double low;
  final double close;
}
