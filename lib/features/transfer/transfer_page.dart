import 'package:material_ui/material_ui.dart';

import '../../ui/starter_ui.dart';

/// Demo USD uses cents. Bound input before parsing for identical web/native results.
int? parseCents(String input) {
  if (!RegExp(r'^(0|[1-9][0-9]{0,6})(\.[0-9]{1,2})?$').hasMatch(input)) {
    return null;
  }
  final parts = input.split('.');
  return int.parse(parts.first) * 100 +
      (parts.length == 1 ? 0 : int.parse(parts.last.padRight(2, '0')));
}

String _usd(int cents) =>
    '\u0024${cents ~/ 100}.${(cents % 100).toString().padLeft(2, '0')}';

enum _Scenario { success, reject, timeout }

enum _Phase { ready, reviewing, sending, unknown, rejected, complete }

class TransferPage extends StatefulWidget {
  const TransferPage({super.key});
  @override
  State<TransferPage> createState() => _TransferPageState();
}

class _TransferPageState extends State<TransferPage> {
  static const _fee = 25;
  final _amount = TextEditingController(text: '25.00');
  var _balance = 10000;
  var _scenario = _Scenario.success;
  var _phase = _Phase.ready;
  var _id = 0;
  int? _pending;

  bool get _locked =>
      const {_Phase.reviewing, _Phase.sending, _Phase.unknown}.contains(_phase);

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _settle() {
    final debit = _pending;
    if (debit == null) return;
    setState(() {
      _balance -= debit;
      _pending = null;
      _phase = _Phase.complete;
    });
  }

  Future<void> _review(int debit) async {
    if (_locked) return;
    setState(() => _phase = _Phase.reviewing);
    final ok = await showAppConfirmation(
      context,
      title: 'Review mock transfer',
      message:
          'Sandbox → Alice\nDebit ${_usd(debit)} · Fee ${_usd(_fee)}\nAlice receives ${_usd(debit - _fee)}',
      confirmLabel: 'Simulate signing',
    );
    if (!mounted) return;
    if (!ok || _scenario == _Scenario.reject) {
      setState(() => _phase = _Phase.rejected);
      return;
    }
    setState(() {
      _id++;
      _pending = debit;
      _phase = _Phase.sending;
    });
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    if (_scenario == _Scenario.timeout) {
      setState(() => _phase = _Phase.unknown);
    } else {
      _settle();
    }
  }

  @override
  Widget build(BuildContext context) {
    final debit = parseCents(_amount.text);
    final valid = debit != null && debit > _fee && debit <= _balance;
    return Scaffold(
      appBar: AppBar(title: const Text('Transfer lab')),
      body: SafeArea(
        child: AppPage(
          title: 'Demo USD · ${_usd(_balance)}',
          subtitle: 'Sandbox only · Local session · No real funds',
          children: [
            AppPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'To Alice · Sandbox',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _amount,
                    enabled: !_locked,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Total debit (USD)',
                      errorText: valid
                          ? null
                          : 'Enter more than 0.25 within balance (2 decimals)',
                    ),
                    onChanged: (_) => setState(() => _phase = _Phase.ready),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Fee ${_usd(_fee)}  ·  Receives ${valid ? _usd(debit - _fee) : '—'}',
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final s in _Scenario.values)
                        ChoiceChip(
                          label: Text(s.name),
                          selected: s == _scenario,
                          onSelected: _locked
                              ? null
                              : (_) => setState(() {
                                  _scenario = s;
                                  _phase = _Phase.ready;
                                }),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Semantics(
                    liveRegion: true,
                    child: Text(switch (_phase) {
                      _Phase.ready => 'Choose a simulated outcome.',
                      _Phase.reviewing => 'Waiting for confirmation…',
                      _Phase.rejected => 'Not signed · No debit',
                      _Phase.sending => 'Sending #$_id…',
                      _Phase.unknown =>
                        '#$_id · Receipt missing. Check before retrying.',
                      _Phase.complete => '#$_id · Settled',
                    }),
                  ),
                  const SizedBox(height: 12),
                  if (_phase == _Phase.unknown)
                    FilledButton(
                      onPressed: _settle,
                      child: Text('Check receipt #$_id'),
                    )
                  else
                    FilledButton(
                      onPressed: !_locked && valid
                          ? () => _review(debit)
                          : null,
                      child: const Text('Review transfer'),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
