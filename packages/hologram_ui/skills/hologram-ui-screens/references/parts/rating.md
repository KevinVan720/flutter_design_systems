# Rating: `HologramRating`

A rating gives a mark on a short scale, such as one to five stars.

**Use it** for what people think of something, such as a guide or a stay.

**Use instead:**

- [`HologramRadioGroup`](radio-group.md) for answers that have names.
- [`HologramSlider`](slider.md) for a value anywhere between two ends.

## How it is made

`HologramRating(…)`

- `required double value`: The number of stars, from 0 to `count`.
- `required ValueChanged<double>? onChanged`: Called with the new value; null disables it.
- `int count = 5`: The most stars.
- `bool allowHalf = false`: Whether half stars can be chosen.
- `bool readOnly = false`: Whether it only shows a value.
- `double size = 28`: The size of a star.
- `String? semanticLabel`: The name for a screen reader.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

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
