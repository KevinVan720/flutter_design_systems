# Rating: `CarbonRating`

A rating gives a mark on a short scale, such as one to five stars.

**Use it** for what people think of something, such as a guide or a stay.

**Use instead:**

- [`CarbonRadioGroup`](radio-group.md) for answers that have names.
- [`CarbonSlider`](slider.md) for a value anywhere between two ends.

## How it is made

`CarbonRating(…)`

- `required double value`: The rating, from 0 to `itemCount`.
- `required ValueChanged<double>? onChanged`: Called with the new rating; null only shows it.
- `int itemCount = 5`: How many stars there are.
- `bool allowHalf = false`: Whether half stars can be given.
- `double? size`: The width and height of a star; null uses the style's `iconSize`, or 24.
- `String? semanticLabel`: The name for a screen reader.

## Rate a guide

Choose a rating for the guide and read the score out of five.

```dart
import 'package:carbon_ui/carbon_ui.dart';

class RateGuide extends StatefulWidget {
  const RateGuide({super.key});
  @override
  State<RateGuide> createState() => _RateGuideState();
}

class _RateGuideState extends State<RateGuide> {
  double score = 3;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      CarbonRating(
        semanticLabel: 'Rate the guide',
        value: score,
        onChanged: (next) => setState(() => score = next),
      ),
      const SizedBox(height: 12),
      Text('${score.round()} of 5'),
    ],
  );
}
```
