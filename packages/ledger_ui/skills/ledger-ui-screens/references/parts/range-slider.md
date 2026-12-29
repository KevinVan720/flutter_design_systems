# Range slider: `LedgerRangeSlider`

A range slider sets a lowest and a highest value on one track.

**Use it** for a filter with two ends, such as a price range.

**Use instead:**

- [`LedgerSlider`](slider.md) for a single value.
- [`LedgerDateRangePicker`](date-range-picker.md) for a first and a last day.

## How it is made

`LedgerRangeSlider(…)`

- `required Widget label`: Names the price range.
- `required LedgerRangeValues values`: Lower and upper prices on the track.
- `required ValueChanged<LedgerRangeValues>? onChanged`: Receives the updated bounds.
- `ValueChanged<LedgerRangeValues>? onChangeEnd`: Called when a drag or a key press settles.
- `double min = 0`: The lowest value.
- `double max = 1`: Largest allowed price.
- `int? divisions`: How many steps the range is cut into; null is continuous.
- `double minGap = 0`: The least the two knobs keep apart.
- `String Function(double)? format`: Formats the selected price in dollars.
- `String? unit`: The word after the span ("days").
- `String? startLabel`: What a screen reader calls the lower knob; null: ui_core's word.
- `String? endLabel`: What a screen reader calls the upper knob; null: ui_core's word.

## Choose a price range

Adjust each end of the price filter. The readout gives the lowest and highest prices in dollars.

```dart
import 'package:ledger_ui/ledger_ui.dart';

class ChoosePriceRange extends StatefulWidget {
  const ChoosePriceRange({super.key});
  @override
  State<ChoosePriceRange> createState() => _ChoosePriceRangeState();
}

class _ChoosePriceRangeState extends State<ChoosePriceRange> {
  var prices = const LedgerRangeValues(20, 60);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 420),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        LedgerRangeSlider(
          values: prices,
          max: 100,
          divisions: 20,
          label: Text('Price'),
          onChanged: (next) => setState(() => prices = next),
          format: (price) => '\$${price.round()}',
        ),
        const SizedBox(height: 12),
        Text('From \$${prices.start.round()} to \$${prices.end.round()}'),
      ],
    ),
  );
}
```

## Show bars above the track

The bars show how many rooms there are at each price. Move either end: the bars outside the range turn quiet and the number of rooms changes. The bars are plain boxes above the slider.

```dart
import 'package:ledger_ui/ledger_ui.dart';

class ShowPrices extends StatefulWidget {
  const ShowPrices({super.key});
  @override
  State<ShowPrices> createState() => _ShowPricesState();
}

class _ShowPricesState extends State<ShowPrices> {
  // How many rooms there are from $0 to $5, from $5 to $10 and so on.
  static const rooms = [
    ...[1, 1, 2, 3, 5, 6, 8, 7, 8, 6],
    ...[5, 5, 4, 3, 3, 2, 1, 1, 1, 0],
  ];

  var prices = const LedgerRangeValues(20, 60);

  bool inside(int i) => i * 5 >= prices.start && i * 5 < prices.end;

  int get found {
    var sum = 0;
    for (final (i, count) in rooms.indexed) {
      if (inside(i)) sum += count;
    }
    return sum;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            // Half a thumb: each bar stands above its own prices.
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: SizedBox(
              height: 64,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                spacing: 2,
                children: [
                  for (final (i, count) in rooms.indexed)
                    Expanded(
                      child: Container(
                        height: 8.0 * count,
                        color: inside(i) ? t.accent : t.hairline,
                      ),
                    ),
                ],
              ),
            ),
          ),
          LedgerRangeSlider(
            values: prices,
            max: 100,
            divisions: 20,
            label: Text('Price'),
            format: (price) => '\$${price.round()}',
            onChanged: (next) => setState(() => prices = next),
          ),
          const SizedBox(height: 12),
          Text('$found rooms'),
        ],
      ),
    );
  }
}
```
