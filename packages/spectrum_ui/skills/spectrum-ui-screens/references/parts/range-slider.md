# Range slider: `SpectrumRangeSlider`

A range slider sets a lowest and a highest value on one track.

**Use it** for a filter with two ends, such as a price range.

**Use instead:**

- [`SpectrumSlider`](slider.md) for a single value.
- [`SpectrumDateRangePicker`](date-range-picker.md) for a first and a last day.

## How it is made

`SpectrumRangeSlider(…)`

- `required SpectrumRangeValues values`: The current start and end.
- `required ValueChanged<SpectrumRangeValues>? onChanged`: Called with the new range as a knob moves. Null disables the slider.
- `double min = 0`: The lowest value.
- `double max = 1`: The highest value.
- `int? divisions`: The number of steps. Null allows any value.
- `double minGap = 0`: The smallest distance between the two knobs.
- `String? labelText`: The label.
- `String? valueText`: The range as text, shown beside the label; null for none.
- `SpectrumSize? size`: The size of the text and the handles; when null, that of its form, or medium without one.
- `bool? emphasized`: Whether the filled part has the accent colour instead of grey; when null, as in its form.
- `bool isThick = false`: Whether the line is thick.
- `bool isPrecise = false`: Whether the handles are narrow, which hides less of the line.
- `String? startLabel`: The name of the first knob, for a screen reader.
- `String? endLabel`: The name of the second knob, for a screen reader.
- `String Function(double)? semanticFormatterCallback`: How a screen reader reads a value.
- `ValueChanged<SpectrumRangeValues>? onChangeStart`: Called when a drag starts.
- `ValueChanged<SpectrumRangeValues>? onChangeEnd`: Called when a drag ends.

## Its pieces

`SpectrumSize`: `xs`, `s`, `m`, `l`, `xl`

## Choose a price range

Adjust each end of the price filter. The readout gives the lowest and highest prices in dollars.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

class ChoosePriceRange extends StatefulWidget {
  const ChoosePriceRange({super.key});

  @override
  State<ChoosePriceRange> createState() => _ChoosePriceRangeState();
}

class _ChoosePriceRangeState extends State<ChoosePriceRange> {
  var prices = const SpectrumRangeValues(20, 60);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 420),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SpectrumRangeSlider(
          values: prices,
          max: 100,
          divisions: 20,
          startLabel: 'Minimum price',
          endLabel: 'Maximum price',
          semanticFormatterCallback: (v) => '\$${v.round()}',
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
import 'package:spectrum_ui/spectrum_ui.dart';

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

  var prices = const SpectrumRangeValues(20, 60);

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
    final t = SpectrumTheme.of(context);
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
                            ? t.colors.heading
                            : t.colors.gray[300],
                      ),
                    ),
                ],
              ),
            ),
          ),
          SpectrumRangeSlider(
            values: prices,
            max: 100,
            divisions: 20,
            startLabel: 'Minimum price',
            endLabel: 'Maximum price',
            onChanged: (next) => setState(() => prices = next),
            semanticFormatterCallback: (price) => '\$${price.round()}',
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
