# Range slider: `CivicRangeSlider`

A range slider sets a lowest and a highest value on one track.

**Use it** for a filter with two ends, such as a price range.

**Use instead:**

- [`CivicSlider`](slider.md) for a single value.
- [`CivicDateRangePicker`](date-range-picker.md) for a first and a last day.

## How it is made

`CivicRangeSlider(…)`

- `required RawRangeValues values`: The range, from its start to its end.
- `required ValueChanged<RawRangeValues>? onChanged`: Receives the range as either end moves.
- `double min = 0`: The track’s start.
- `double max = 1`: The track’s end.
- `int? divisions`: How many steps the track has.
- `double minGap = 0`: The least distance between the ends.
- `String? labelText`: Asks for the range.
- `String? helperText`: The help text under it.
- `String? errorText`: What to fix; null while the range is fine.
- `bool isQuestion = false`: Whether the label is a question of its own on a page that asks a few (How much do you read a week?): it stands at a fieldset's legend size, as a question's does; else in the body's weight, as every field's label.
- `String Function(double)? valueLabel`: Says a value as text, at each end and to a screen reader.
- `String Function(String, String)? rangeLabel`: The range in words over the track, from each end's words; null: the reader's "`start` to `end`", each end set apart from the sentence.
- `String? startLabel`: What a screen reader calls the lower thumb; null: ui_core's words.
- `String? endLabel`: What a screen reader calls the upper thumb.
- `bool showLimits = true`: Whether the least and greatest values stand under the track's ends.
- `ValueChanged<RawRangeValues>? onChangeStart`: Called as a drag begins.
- `ValueChanged<RawRangeValues>? onChangeEnd`: Called as a drag ends.

## Choose a price range

Adjust each end of the price filter. The readout gives the lowest and highest prices in dollars.

```dart
import 'package:civic_ui/civic_ui.dart';

class ChoosePriceRange extends StatefulWidget {
  const ChoosePriceRange({super.key});
  @override
  State<ChoosePriceRange> createState() => _ChoosePriceRangeState();
}

class _ChoosePriceRangeState extends State<ChoosePriceRange> {
  RawRangeValues prices = const RawRangeValues(40, 120);

  @override
  Widget build(BuildContext context) => CivicRangeSlider(
    labelText: 'Price',
    values: prices,
    max: 200,
    divisions: 20,
    valueLabel: (price) => '\$${price.round()}',
    onChanged: (next) => setState(() => prices = next),
  );
}
```

## Show bars above the track

The bars show how many rooms there are at each price. Move either end: the bars outside the range turn quiet and the number of rooms changes. The bars are plain boxes above the slider.

```dart
import 'package:civic_ui/civic_ui.dart';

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

  var prices = const RawRangeValues(20, 60);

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
    final t = context.civicTheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            // Half a thumb: each bar stands above its own prices.
            padding: const EdgeInsets.symmetric(horizontal: 24),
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
                        color: inside(i) ? t.action : t.rule,
                      ),
                    ),
                ],
              ),
            ),
          ),
          CivicRangeSlider(
            values: prices,
            max: 100,
            divisions: 20,
            showLimits: false,
            startLabel: 'Minimum price',
            endLabel: 'Maximum price',
            valueLabel: (price) => '\$${price.round()}',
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
