# Rating: `KeycapRating`

A rating gives a mark on a short scale, such as one to five stars.

**Use it** for what people think of something, such as a guide or a stay.

**Use instead:**

- [`KeycapRadioGroup`](radio-group.md) for answers that have names.
- [`KeycapSlider`](slider.md) for a value anywhere between two ends.

## How it is made

`KeycapRating(…)`

- `required double value`: How many stars are filled.
- `required ValueChanged<double>? onChanged`: Called with the new value; null turns it off.
- `int itemCount = 5`: How many stars there are.
- `bool allowHalf = false`: Whether half stars can be set.
- `bool readOnly = false`: Whether it only shows `value`.
- `double size = 28`: The width and height of a star.
- `String? semanticLabel`: Its name, for a screen reader.

## Rate a guide

Choose a rating for the guide and read the score out of five.

```dart
import 'package:keycap_ui/keycap_ui.dart';

class RateGuide extends StatefulWidget {
  const RateGuide({super.key});
  @override
  State<RateGuide> createState() => _RateGuideState();
}

class _RateGuideState extends State<RateGuide> {
  int score = 3;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      KeycapRating(
        semanticLabel: 'Rate the guide',
        value: score.toDouble(),
        onChanged: (next) => setState(() => score = next.round()),
      ),
      const SizedBox(height: 12),
      Text('Rated $score out of 5'),
    ],
  );
}
```
