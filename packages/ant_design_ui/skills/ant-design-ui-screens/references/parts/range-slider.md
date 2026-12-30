# Range slider: `AntRangeSlider`

A range slider sets a lowest and a highest value on one track.

**Use it** for a filter with two ends, such as a price range.

**Use instead:**

- [`AntSlider`](slider.md) for a single value.
- [`AntDateRangePicker`](date-range-picker.md) for a first and a last day.

## How it is made

`AntRangeSlider(…)`

- `required AntRangeValues values`: Where the two handles stand.
- `required ValueChanged<AntRangeValues>? onChanged`: Called while one is dragged; null turns it off.
- `double min = 0`: Its least value.
- `double max = 100`: Its largest value.
- `int? divisions`: How many steps it has; any value when null.
- `double minGap = 0`: The least there is between the two.
- `List<AntSliderMark> marks = const []`: Words under some of its values, each with a dot on the line.
- `bool showTicks = false`: Whether there is a dot on the line for each of the `divisions`.
- `String Function(double)? tooltip`: What a handle's bubble says for a value; the number when null.
- `bool showTooltip = true`: Whether the value is shown above a handle under the pointer or while it is dragged; never on a phone.
- `String? startLabel`: What a screen reader calls the first handle.
- `String? endLabel`: What a screen reader calls the second one.
- `String Function(double)? semanticFormatterCallback`: What a screen reader says for a value; the bubble's words when null.
- `ValueChanged<AntRangeValues>? onChangeStart`: Called when a drag begins.
- `ValueChanged<AntRangeValues>? onChangeEnd`: Called when a drag ends.

## Its pieces

`AntSliderMark(value, label)`

- `double value`: The value.
- `String label`: The label.

## Choose a price range

Adjust each end of the price filter. The readout gives the lowest and highest prices in dollars.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class ChoosePriceRange extends StatefulWidget {
  const ChoosePriceRange({super.key});

  @override
  State<ChoosePriceRange> createState() => _ChoosePriceRangeState();
}

class _ChoosePriceRangeState extends State<ChoosePriceRange> {
  var prices = const AntRangeValues(20, 60);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 420),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AntRangeSlider(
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
import 'package:ant_design_ui/ant_design_ui.dart';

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

  var prices = const AntRangeValues(20, 60);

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
    final t = AntTheme.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            // Half a handle: each bar stands above its own prices.
            padding: const EdgeInsets.symmetric(horizontal: 7),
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
                            ? t.colors.primary.base
                            : t.colors.fill,
                      ),
                    ),
                ],
              ),
            ),
          ),
          AntRangeSlider(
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
