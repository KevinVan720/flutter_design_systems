# Range slider: `CarbonRangeSlider`

A range slider sets a lowest and a highest value on one track.

**Use it** for a filter with two ends, such as a price range.

**Use instead:**

- [`CarbonSlider`](slider.md) for a single value.
- [`CarbonDateRangePicker`](date-range-picker.md) for a first and a last day.

## How it is made

`CarbonRangeSlider(…)`

- `required CarbonRangeValues values`: The two values.
- `required ValueChanged<CarbonRangeValues>? onChanged`: Called as a thumb moves; null turns it off.
- `double min = 0`: The least value.
- `double max = 1`: The most.
- `int? divisions`: How many steps the line has; smooth when null.
- `double minGap = 0`: The minimum space kept between the two values.
- `String? labelText`: Its label over it, in label-01 (the screen reader's name for both thumbs and inputs unless `startLabel` and `endLabel` name them).
- `bool showRange = true`: Whether `min` and `max` show as text either side of the track (through `valueText`) where there is room, as Carbon's.
- `bool showInput = true`: Whether a number input shows at each end, the lower value's before the track and the upper's after it, where there is room, as Carbon's.
- `String? startLabel`: The lower thumb's name for a screen reader.
- `String? endLabel`: The upper thumb's name.
- `String Function(double)? valueText`: A value as text, for a screen reader.
- `ValueChanged<RawRangeValues>? onChangeStart`: Called as a drag starts.
- `ValueChanged<RawRangeValues>? onChangeEnd`: Called as it ends.

## Choose a price range

Adjust each end of the price filter. The readout gives the lowest and highest prices in dollars.

```dart
import 'package:carbon_ui/carbon_ui.dart';
import 'package:ui_core/ui_core.dart';

class ChoosePriceRange extends StatefulWidget {
  const ChoosePriceRange({super.key});
  @override
  State<ChoosePriceRange> createState() => _ChoosePriceRangeState();
}

class _ChoosePriceRangeState extends State<ChoosePriceRange> {
  var prices = const RawRangeValues(20, 60);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 420),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CarbonRangeSlider(
          values: prices,
          max: 100,
          divisions: 20,
          startLabel: 'Minimum price',
          endLabel: 'Maximum price',
          onChanged: (next) => setState(() => prices = next),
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
import 'package:carbon_ui/carbon_ui.dart';
import 'package:ui_core/ui_core.dart';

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
    final t = context.carbonTheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            // Half a thumb: each bar stands above its own prices.
            padding: const EdgeInsets.symmetric(horizontal: 10),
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
                        color: inside(i)
                            ? t.colors.interactive
                            : t.colors.borderSubtle01,
                      ),
                    ),
                ],
              ),
            ),
          ),
          CarbonRangeSlider(
            values: prices,
            max: 100,
            divisions: 20,
            showRange: false,
            showInput: false,
            startLabel: 'Minimum price',
            endLabel: 'Maximum price',
            onChanged: (next) => setState(() => prices = next),
          ),
          const SizedBox(height: 12),
          Text(
            '$found rooms, '
            '\$${prices.start.round()} to \$${prices.end.round()}',
          ),
        ],
      ),
    );
  }
}
```
