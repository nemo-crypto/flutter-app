import 'package:material_ui/material_ui.dart';

String marketPrice(double value, int decimals) {
  final [whole, fraction] = value.toStringAsFixed(decimals).split('.');
  final grouped = whole.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
  return '$grouped.$fraction';
}

String marketPercent(double value, [int decimals = 2]) =>
    '${value > 0
        ? '+'
        : value < 0
        ? '−'
        : ''}${value.abs().toStringAsFixed(decimals)}%';

String marketVolume(double value) => value >= 1e9
    ? '${(value / 1e9).toStringAsFixed(2)}B'
    : '${(value / 1e6).toStringAsFixed(2)}M';

String marketTime(DateTime date) =>
    '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

Color moveColor(BuildContext context, double value) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  return value >= 0
      ? Color(dark ? 0xff72deb0 : 0xff08744f)
      : Color(dark ? 0xffffa99b : 0xffa83d35);
}
