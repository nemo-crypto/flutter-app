import 'package:material_ui/material_ui.dart';

import '../../../ui/starter_ui.dart';
import '../data/mock_market_repository.dart';
import '../domain/market_models.dart';
import 'market_detail.dart';
import 'market_format.dart';

class MarketsPage extends StatefulWidget {
  const MarketsPage({
    super.key,
    this.repository = const MockMarketRepository(),
  });

  final MockMarketRepository repository;

  @override
  State<MarketsPage> createState() => _MarketsPageState();
}

enum _Sort { listed, change, volume }

class _MarketsPageState extends State<MarketsPage> {
  final _search = TextEditingController();
  final _watchlist = <MarketId>{};
  var _kind = MarketKind.spot;
  var _sort = _Sort.listed;
  var _watchOnly = false;
  var _frame = 0;
  String? _selectedSymbol;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _toggleSaved(MarketId market) => setState(() {
    if (!_watchlist.remove(market)) _watchlist.add(market);
  });

  void _selectQuote(MarketQuote quote, bool wide) {
    FocusScope.of(context).unfocus();
    setState(() => _selectedSymbol = quote.id.symbol);
    if (wide) return;
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (routeContext) => Scaffold(
          appBar: AppBar(title: const Text('Market details')),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: StatefulBuilder(
                builder: (context, updateDetail) => MarketDetail(
                  quote: quote,
                  frame: _frame,
                  repository: widget.repository,
                  saved: _watchlist.contains(quote.id),
                  onToggleSaved: () {
                    _toggleSaved(quote.id);
                    updateDetail(() {});
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final quotes = widget.repository.quotes(_kind, _frame);
    final query = _search.text.trim().toLowerCase();
    final visible = quotes.where((quote) {
      if (_watchOnly && !_watchlist.contains(quote.id)) return false;
      return '${quote.id.symbol}/USDT ${quote.id.symbol}USDT ${quote.name}'
          .toLowerCase()
          .contains(query);
    }).toList();
    switch (_sort) {
      case _Sort.listed:
        break;
      case _Sort.change:
        visible.sort((a, b) => b.changePercent.compareTo(a.changePercent));
      case _Sort.volume:
        visible.sort((a, b) => b.volume24h.compareTo(a.volume24h));
    }
    final selected =
        visible
            .where((quote) => quote.id.symbol == _selectedSymbol)
            .firstOrNull ??
        visible.firstOrNull;
    final stamp = widget.repository.timestamp(_frame);
    return LayoutBuilder(
      builder: (context, layout) {
        final wide = layout.maxWidth >= 920;
        final list = _marketList(visible, selected, wide, context);
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(wide ? 32 : 16, 20, wide ? 32 : 16, 26),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1240),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _MarketOverview(
                    quotes: quotes.take(2).toList(growable: false),
                    timeLabel: marketTime(stamp),
                    onAdvance: () => setState(() {
                      _frame = (_frame + 1) % MockMarketRepository.frameCount;
                    }),
                  ),
                  const SizedBox(height: 20),
                  if (wide && selected != null)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 5, child: list),
                        const SizedBox(width: 18),
                        Expanded(
                          flex: 6,
                          child: MarketDetail(
                            key: ValueKey(selected.id),
                            quote: selected,
                            frame: _frame,
                            repository: widget.repository,
                            saved: _watchlist.contains(selected.id),
                            onToggleSaved: () => _toggleSaved(selected.id),
                          ),
                        ),
                      ],
                    )
                  else
                    list,
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _marketList(
    List<MarketQuote> visible,
    MarketQuote? selected,
    bool wide,
    BuildContext context,
  ) {
    final colors = Theme.of(context).colorScheme;
    return AppPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedButton<MarketKind>(
            showSelectedIcon: false,
            segments: [
              for (final market in MarketKind.values)
                ButtonSegment(value: market, label: Text(market.label)),
            ],
            selected: {_kind},
            onSelectionChanged: (value) => setState(() => _kind = value.single),
          ),
          const SizedBox(height: 14),
          TextField(
            key: const Key('market-search'),
            controller: _search,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              isDense: true,
              prefixIcon: const Icon(Icons.search, size: 20),
              hintText: 'Search assets',
              suffixIcon: _search.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      onPressed: () => setState(_search.clear),
                      icon: const Icon(Icons.close, size: 18),
                    ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Wrap(
                  children: [
                    FilterChip(
                      key: const Key('market-watchlist'),
                      label: const Text('Watchlist'),
                      selected: _watchOnly,
                      onSelected: (value) => setState(() => _watchOnly = value),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<_Sort>(
                tooltip: 'Sort markets',
                initialValue: _sort,
                onSelected: (value) => setState(() => _sort = value),
                icon: const Icon(Icons.swap_vert),
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: _Sort.listed,
                    child: Text('Default order'),
                  ),
                  PopupMenuItem(value: _Sort.change, child: Text('24h change')),
                  PopupMenuItem(value: _Sort.volume, child: Text('24h volume')),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (visible.isEmpty)
            AppMessage(
              icon: _watchOnly ? Icons.star_border : Icons.search_off,
              title: _search.text.trim().isEmpty
                  ? 'No saved assets in this market'
                  : 'No matching assets',
              detail: _search.text.trim().isEmpty
                  ? 'Open an asset to add it to your watchlist.'
                  : 'Try a symbol or asset name.',
            )
          else ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 8, 6, 2),
              child: Row(
                children: [
                  const Expanded(child: Text('Pair')),
                  Text(
                    'Price / 24h',
                    style: TextStyle(color: colors.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            for (final quote in visible)
              _MarketRow(
                quote: quote,
                selected: wide && quote.id == selected?.id,
                saved: _watchlist.contains(quote.id),
                onTap: () => _selectQuote(quote, wide),
              ),
          ],
        ],
      ),
    );
  }
}

class _MarketOverview extends StatelessWidget {
  const _MarketOverview({
    required this.quotes,
    required this.timeLabel,
    required this.onAdvance,
  });

  final List<MarketQuote> quotes;
  final String timeLabel;
  final VoidCallback onAdvance;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xff10241d), Color(0xff1a4738)],
        ),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Crypto markets',
                      style: text.headlineSmall?.copyWith(
                        color: const Color(0xfff0fcf5),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Mock data · $timeLabel UTC',
                      style: text.labelMedium?.copyWith(
                        color: const Color(0xffa9cbbc),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                key: const Key('market-next-frame'),
                tooltip: 'Advance mock quote',
                onPressed: onAdvance,
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xff2d5144),
                  foregroundColor: const Color(0xffe1f4eb),
                ),
                icon: const Icon(Icons.skip_next_rounded),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: Color(0xff416256), height: 1),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final quote in quotes)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${quote.id.symbol} / USDT',
                        style: text.labelMedium?.copyWith(
                          color: const Color(0xffa9cbbc),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        marketPrice(quote.price, quote.precision),
                        style: text.titleMedium?.copyWith(
                          color: const Color(0xfff0fcf5),
                        ),
                      ),
                      Text(
                        marketPercent(quote.changePercent),
                        style: text.labelMedium?.copyWith(
                          color: quote.changePercent >= 0
                              ? const Color(0xff90edbd)
                              : const Color(0xffffa99b),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MarketRow extends StatelessWidget {
  const _MarketRow({
    required this.quote,
    required this.selected,
    required this.saved,
    required this.onTap,
  });

  final MarketQuote quote;
  final bool selected;
  final bool saved;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final changeColor = moveColor(context, quote.changePercent);
    return Material(
      color: selected ? colors.secondaryContainer : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        key: ValueKey('market-row-${quote.id.symbol}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
          child: Row(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                  shape: BoxShape.circle,
                ),
                child: SizedBox.square(
                  dimension: 34,
                  child: Center(
                    child: Text(
                      quote.id.symbol.substring(0, 1),
                      style: theme.textTheme.labelLarge,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${quote.id.symbol}/USDT',
                      style: theme.textTheme.titleSmall,
                    ),
                    Text(
                      quote.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              if (saved)
                Icon(
                  Icons.star,
                  size: 15,
                  color: colors.primary,
                  semanticLabel: 'Saved',
                ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    marketPrice(quote.price, quote.precision),
                    style: theme.textTheme.titleSmall,
                  ),
                  Text(
                    marketPercent(quote.changePercent),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: changeColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
