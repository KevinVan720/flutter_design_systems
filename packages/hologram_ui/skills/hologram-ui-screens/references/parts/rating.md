# Rating: `HologramRating`

A rating gives a mark on a short scale, such as one to five stars.

**Use it** for what people think of something, such as a guide or a stay.

**Use instead:**

- [`HologramRadioGroup`](radio-group.md) for answers that have names.
- [`HologramSlider`](slider.md) for a value anywhere between two ends.

## How it is made

`HologramRating(…)`

- `required double value`: How many stars are lit: 0 to `count`.
- `required ValueChanged<double>? onChanged`: Called with the new value; null turns it off.
- `int count = 5`: How many stars.
- `bool allowHalf = false`: Whether a star's first half sets a half.
- `bool readOnly = false`: Whether it only shows a value.
- `double size = 28`: A star's box; a target is never smaller than 40 square.
- `String? semanticLabel`: What a screen reader calls it.
- `FocusNode? focusNode`: Its focus node.
- `bool autofocus = false`: Whether it takes focus when it first appears.

## Rate a guide

Choose a rating for the guide and read the score out of five.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
      HologramRating(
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
