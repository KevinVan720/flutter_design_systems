# Rating: `PixelRating`

A rating gives a mark on a short scale, such as one to five stars.

**Use it** for what people think of something, such as a guide or a stay.

**Use instead:**

- [`PixelRadioGroup`](radio-group.md) for answers that have names.
- [`PixelSlider`](slider.md) for a value anywhere between two ends.

## How it is made

`PixelRating(…)`

- `required double value`: The number of filled stars.
- `required ValueChanged<double>? onChanged`: Called with the new value; null disables it.
- `int count = 5`: The number of all stars.
- `bool allowHalf = false`: Whether half stars can be given.
- `bool readOnly = false`: Whether it only shows `value`.
- `String? semanticLabel`: The name for a screen reader.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Used with it: [`PixelGapY`](page.md).

## Rate a guide

Choose a rating for the guide and read the score out of five.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
      PixelRating(
        semanticLabel: 'Rate the guide',
        value: score.toDouble(),
        onChanged: (next) => setState(() => score = next.round()),
      ),
      const PixelGapY(6),
      Text('Rated $score out of 5'),
    ],
  );
}
```
