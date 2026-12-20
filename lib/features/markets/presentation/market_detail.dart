import 'package:material_ui/material_ui.dart';

import '../../../ui/starter_ui.dart';
import '../data/mock_market_repository.dart';
import '../domain/market_models.dart';
import 'market_chart.dart';
import 'market_format.dart';

class MarketDetail extends StatefulWidget {
  const MarketDetail({
    super.key,
    required this.quote,
    required this.frame,
    required this.saved,
    required this.onToggleSaved,
    this.repository = const MockMarketRepository(),
  });

  final MarketQuote quote;
  final int frame;
  final bool saved;
  final VoidCallback onToggleSaved;
  final MockMarketRepository repository;

  @override
  State<MarketDetail> createState() => _MarketDetailState();
}

class _MarketDetailState extends State<MarketDetail> {
  var _interval = CandleInterval.hour;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final quote = widget.quote;
    final perpetual = quote.perpetual;
    final candles = widget.repository.candles(quote, _interval, widget.frame);
    return AppPanel(
      child: Column(
        key: const Key('market-detail'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${quote.id.symbol}/USDT',
                      style: theme.textTheme.titleLarge,
                    ),
                    Text(
                      '${quote.name} · ${quote.id.kind.label} · Mock',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              IconButton(
                key: const Key('market-detail-watch'),
                tooltip: widget.saved
                    ? 'Remove from watchlist'
                    : 'Add to watchlist',
                onPressed: widget.onToggleSaved,
                icon: Icon(widget.saved ? Icons.star : Icons.star_border),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 4,
            children: [
              Text(
                marketPrice(quote.price, quote.precision),
                style: theme.textTheme.headlineMedium,
              ),
              Text(
                '${marketPercent(quote.changePercent)} · 24h',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: moveColor(context, quote.changePercent),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Align(
            alignment: Alignment.centerLeft,
            child: SegmentedButton<CandleInterval>(
              showSelectedIcon: false,
              segments: [
                for (final interval in CandleInterval.values)
                  ButtonSegment(value: interval, label: Text(interval.label)),
              ],
              selected: {_interval},
              onSelectionChanged: (value) =>
                  setState(() => _interval = value.single),
            ),
          ),
          const SizedBox(height: 8),
          MarketChart(
            key: ValueKey((quote.id, _interval, widget.frame)),
            candles: candles,
            precision: quote.precision,
          ),
          const SizedBox(height: 12),
          const Divider(),
          Wrap(
            spacing: 18,
            runSpacing: 10,
            children: [
              _Metric('24h high', marketPrice(quote.high24h, quote.precision)),
              _Metric('24h low', marketPrice(quote.low24h, quote.precision)),
              _Metric('24h volume', '${marketVolume(quote.volume24h)} USDT'),
            ],
          ),
          if (perpetual != null) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 6),
              child: Divider(),
            ),
            Wrap(
              spacing: 18,
              runSpacing: 10,
              children: [
                _Metric(
                  'Mark price',
                  marketPrice(perpetual.markPrice, quote.precision),
                ),
                _Metric(
                  'Index price',
                  marketPrice(perpetual.indexPrice, quote.precision),
                ),
                _Metric(
                  'Funding rate',
                  marketPercent(perpetual.fundingRatePercent, 3),
                ),
                _Metric(
                  'Open interest',
                  '${marketVolume(perpetual.openInterest)} USDT',
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SizedBox(
      width: 128,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: text.bodySmall),
          const SizedBox(height: 4),
          Text(value, style: text.titleSmall),
        ],
      ),
    );
  }
}
